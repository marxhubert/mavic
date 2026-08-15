# Mavic — macOS Vim Config

macOS dev-machine bootstrap: tools + configuration, in one command.

## Usage

```bash
./install.sh
```

On a fresh machine: Xcode CLT → Homebrew → formulae → prettier (npm) →
csharpier (dotnet) → configs → PATH. The script is **idempotent**:
safe to re-run (existing `~/.vimrc` files are backed up as `.bak`).

## Contents

| File                  | Role                                                        |
|-----------------------|-------------------------------------------------------------|
| `install.sh`          | Main script (install + config)                              |
| `Brewfile`            | Homebrew formulae (vim, formatters, zig)                    |
| `vimrc`               | Vim configuration (source → `~/.vimrc`)                     |
| `sync.sh`             | Copies local configs back to this repo's sources            |

## What it installs

- **Homebrew** : vim, php-cs-fixer, clang-format, shfmt, black, zig
- **npm global** : prettier (JS/TS/JSON/HTML/CSS/Markdown/Vue/YAML)
- **dotnet global tool** : csharpier (C#)
- **Configs** : `~/.vimrc` (indentation + auto-format on `:w` for
  Dart, Zig, PHP, Rust, C/C++, Go, C#, JS/TS, Markdown, XML, shell,
  Python…)
- **PATH** (idempotent additions to `~/.zshrc`) : `/opt/homebrew/bin`,
  `~/.dotnet/tools`, `~/.cargo/bin`

## Not included (manual install)

- **Flutter SDK** (`dart format`) : large download, install from
  flutter.dev — the script detects it and warns
- **Full Xcode** (only the Command Line Tools are installed)

## Synchronisation (configs → sources)

The **source** config in this repo is `vimrc`. After editing `~/.vimrc`
locally, sync it back and commit:

```bash
./sync.sh                 # copies ~/.vimrc here
git diff                  # review the diff before committing
git commit -am "…"
```

Conversely, `./install.sh` goes the other way: sources → local configs
(with a `.bak` backup of the existing file).
