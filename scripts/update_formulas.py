"""Bring each formula to the newest GitHub release of its project.

Prints one "name to version" line for each formula file that it changes.
With --check it changes nothing, and fails if a formula is behind.
"""

import argparse
import hashlib
import io
import re
import subprocess
import sys
import tarfile
import urllib.request
from pathlib import Path

ARCHIVE = re.compile(
    r'url "(?P<repo>https://github\.com/[^/"]+/[^/"]+)/releases/download/v(?P<version>[\d.]+)/(?P<file>[^"]+)"'
    r'(?P<gap>\s+)sha256 "[0-9a-f]{64}"'
)


def fetch(url):
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.url, response.read()


def order(version):
    return tuple(int(part) for part in version.split("."))


def newest_release(repo, fetch):
    address, _ = fetch(f"{repo}/releases/latest")
    tag = re.search(r"/releases/tag/v(\d+(?:\.\d+)*)$", address)
    if not tag:
        raise ValueError(f"{repo}: no release version in {address}")
    return tag[1]


def archives(path, text):
    found = list(ARCHIVE.finditer(text))
    if not found or len(found) != len(re.findall(r'^\s*url "', text, re.M)):
        raise ValueError(f"{path}: expected only GitHub release archives, each followed by its sha256")
    return found


def behind(path, fetch=fetch):
    """Return a message if the formula names an older release than the newest one, else None."""
    found = archives(path, path.read_text())
    oldest = min((match["version"] for match in found), key=order)
    newest = newest_release(found[0]["repo"], fetch)
    if order(oldest) >= order(newest):
        return None
    return (
        f"{path.stem} is at {oldest}, but {newest} is released. "
        "Run `python3 scripts/update_formulas.py` and commit the result."
    )


def recipe(path):
    """Return the newest revision of the formula that has a test.

    A release job in the snapper repository replaces the whole file with a
    generated one that has no test and does not pass the audit.
    """
    text = path.read_text()
    if "test do" in text:
        return text
    git = ["git", "-C", str(path.parent)]
    log = subprocess.run([*git, "log", "--format=%H", "--", path.name], check=True, capture_output=True, text=True)
    for commit in log.stdout.split():
        show = subprocess.run([*git, "show", f"{commit}:./{path.name}"], capture_output=True, text=True)
        if show.returncode == 0 and "test do" in show.stdout:
            return show.stdout
    raise ValueError(f"{path}: no revision of this formula has a test")


def programs(text):
    """Return the names that the formula installs into bin."""
    return {name for line in re.findall(r"^\s*bin\.install (.+)$", text, re.M) for name in re.findall(r'"([^"]+)"', line)}


def digest_of(url, wanted, fetch):
    """Hash the archive. An archive that lacks a program of the formula is an error: brew could not install it."""
    data = fetch(url)[1]
    if wanted:
        with tarfile.open(fileobj=io.BytesIO(data)) as archive:
            missing = wanted - {Path(name).name for name in archive.getnames()}
        if missing:
            raise ValueError(f"{url}: the formula installs {', '.join(sorted(missing))}, which is not in the archive")
    return hashlib.sha256(data).hexdigest()


def update(path, fetch=fetch):
    """Rewrite the formula if it is behind and return its new version, else None."""
    current = path.read_text()
    text = recipe(path)
    wanted = programs(text)
    repo = archives(path, text)[0]["repo"]
    in_use = [match["version"] for match in ARCHIVE.finditer(current)]
    newest = max([*in_use, newest_release(repo, fetch)], key=order)

    def renew(match):
        file = match["file"].replace(match["version"], newest)
        url = f"{match['repo']}/releases/download/v{newest}/{file}"
        digest = digest_of(url, wanted, fetch)
        return f'url "{url}"{match["gap"]}sha256 "{digest}"'

    # Hash the archives even at an unchanged version: a release can be published again under its old tag.
    text = ARCHIVE.sub(renew, text)
    if text == current:
        return None
    path.write_text(text)
    return newest


def main():
    parser = argparse.ArgumentParser(description="Bring each formula to the newest release of its project.")
    parser.add_argument("--check", action="store_true", help="change nothing, fail if a formula is behind")
    check = parser.parse_args().check

    formulas = sorted(Path(__file__).resolve().parent.parent.glob("Formula/*.rb"))
    if check:
        return "\n".join(filter(None, map(behind, formulas))) or None
    for path in formulas:
        version = update(path)
        if version:
            print(f"{path.stem} to {version}")


if __name__ == "__main__":
    sys.exit(main())
