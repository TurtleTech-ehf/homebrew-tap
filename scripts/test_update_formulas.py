import hashlib
import io
import re
import subprocess
import tarfile
import tempfile
import unittest
import urllib.error
from pathlib import Path

from update_formulas import behind, update

REPO = "https://github.com/example/tool"
PLATFORMS = ("aarch64-apple-darwin", "x86_64-unknown-linux-gnu")


def formula(version, test=True, build=""):
    archives = "\n".join(
        f'  url "{REPO}/releases/download/v{version}/tool-{platform}.tar.xz"\n'
        f'  sha256 "{digest(version, platform, build)}"'
        for platform in PLATFORMS
    )
    return f"class Tool < Formula\n{archives}\n" + ("  test do\n  end\n" if test else "") + "end\n"


def content(version, platform, build):
    return f"{version} {platform} {build}".encode()


def digest(version, platform, build):
    return hashlib.sha256(content(version, platform, build)).hexdigest()


def releases(latest, missing=(), build=""):
    def fetch(url):
        if url == f"{REPO}/releases/latest":
            return f"{REPO}/releases/tag/v{latest}", b""
        archive = re.fullmatch(rf"{REPO}/releases/download/v([\d.]+)/tool-(.+)\.tar\.xz", url)
        if archive and archive[2] not in missing:
            return url, content(archive[1], archive[2], build)
        raise urllib.error.HTTPError(url, 404, "Not Found", None, None)

    return fetch


class UpdateTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.path = Path(folder.name) / "tool.rb"
        self.git("init", "-q")

    def git(self, *arguments):
        identity = ["-c", "user.name=Test", "-c", "user.email=test@example.org"]
        subprocess.run(["git", "-C", self.path.parent, *identity, *arguments], check=True)

    def commit(self, text):
        self.path.write_text(text)
        self.git("add", "tool.rb")
        self.git("commit", "-q", "-m", "tool")

    def test_every_platform_moves_to_the_newest_release(self):
        self.commit(formula("0.9.0"))
        self.assertEqual(update(self.path, releases("0.10.0")), "0.10.0")
        self.assertEqual(self.path.read_text(), formula("0.10.0"))

    def test_current_formula_stays_untouched(self):
        self.commit(formula("0.10.0"))
        self.assertIsNone(update(self.path, releases("0.10.0")))
        self.assertEqual(self.path.read_text(), formula("0.10.0"))

    def test_older_release_marked_as_latest_is_ignored(self):
        self.commit(formula("0.10.0"))
        self.assertIsNone(update(self.path, releases("0.9.1")))

    def test_replaced_formula_gets_its_test_back_at_the_new_version(self):
        self.commit(formula("0.9.0"))
        self.commit(formula("0.10.0", test=False))
        self.assertEqual(update(self.path, releases("0.10.0")), "0.10.0")
        self.assertEqual(self.path.read_text(), formula("0.10.0"))

    def test_archives_published_again_under_the_same_version_get_their_new_hash(self):
        self.commit(formula("0.10.0"))
        self.commit(formula("0.10.0", test=False, build="second"))
        self.assertEqual(update(self.path, releases("0.10.0", build="second")), "0.10.0")
        self.assertEqual(self.path.read_text(), formula("0.10.0", build="second"))

    def test_release_without_an_archive_changes_nothing(self):
        self.commit(formula("0.9.0"))
        with self.assertRaises(urllib.error.HTTPError):
            update(self.path, releases("0.10.0", missing=PLATFORMS[1:]))
        self.assertEqual(self.path.read_text(), formula("0.9.0"))

    def test_archive_without_a_program_of_the_formula_changes_nothing(self):
        def packed(*names):
            data = io.BytesIO()
            with tarfile.open(fileobj=data, mode="w:xz") as archive:
                for name in names:
                    archive.addfile(tarfile.TarInfo(f"tool-1/{name}"))
            return data.getvalue()

        def fetch_of(data):
            return lambda url: (f"{REPO}/releases/tag/v0.10.0", b"") if url.endswith("/latest") else (url, data)

        text = formula("0.9.0").replace("  test do", '  bin.install "tool", "tool-docs"\n  test do')
        self.commit(text)
        with self.assertRaisesRegex(ValueError, "installs tool-docs, which is not in the archive"):
            update(self.path, fetch_of(packed("tool", "README.md")))
        self.assertEqual(self.path.read_text(), text)
        self.assertEqual(update(self.path, fetch_of(packed("tool", "tool-docs"))), "0.10.0")

    def test_check_names_both_versions_when_the_formula_is_behind(self):
        self.commit(formula("0.9.0"))
        message = behind(self.path, releases("0.10.0"))
        self.assertIn("tool is at 0.9.0, but 0.10.0 is released", message)
        self.assertEqual(self.path.read_text(), formula("0.9.0"))

    def test_check_accepts_a_formula_that_is_not_behind(self):
        self.commit(formula("0.10.0"))
        self.assertIsNone(behind(self.path, releases("0.10.0")))
        self.assertIsNone(behind(self.path, releases("0.9.1")))

    def test_address_that_cannot_be_updated_is_an_error(self):
        self.commit(formula("0.9.0") + '  url "https://example.org/tool.tar.gz"\n')
        with self.assertRaises(ValueError):
            update(self.path, releases("0.10.0"))


if __name__ == "__main__":
    unittest.main()
