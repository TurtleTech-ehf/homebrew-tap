# TurtleTech Homebrew Tap

| Formula | What it is | Platforms |
|---|---|---|
| `snapper-fmt` | [snapper](https://github.com/TurtleTech-ehf/snapper), a semantic line break formatter for Org, LaTeX, Markdown and other prose. Installs the command `snapper`. | macOS and Linux, each on ARM and x86_64 |

## Install

```sh
brew install TurtleTech-ehf/tap/snapper-fmt
snapper --version
```

## Upgrade

```sh
brew update
brew upgrade snapper-fmt
```

## Remove

```sh
brew uninstall snapper-fmt
brew untap TurtleTech-ehf/tap
```

## Update a formula

The workflow `Check formula versions` runs once a day and fails if a formula is behind the newest GitHub release of its
project. To update the formulas, run this in a full clone, review the result with `git diff` and commit it:

```sh
python3 scripts/update_formulas.py
```

The release job of snapper runs the same script. The script stops when an archive lacks a program that the formula installs.
