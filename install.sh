#!/usr/bin/env bash
# install.sh — full dev-machine bootstrap.
#
# Installs (if missing): Xcode CLT, Homebrew, all formulae from the
# Brewfile, prettier (npm), csharpier (dotnet), then copies the configs
# (vimrc) and appends useful PATH entries to ~/.zshrc.
#
# Usage:  ./install.sh
# Safe to re-run: everything is idempotent.

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BREWFILE="$DIR/Brewfile"

say()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mWARN\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31mERROR\033[0m %s\n' "$*" >&2; exit 1; }

# --- macOS prerequisites ----------------------------------------------------
[[ "$(uname -s)" == "Darwin" ]] || die "This script targets macOS only."

if ! xcode-select -p >/dev/null 2>&1; then
  say "Installing Xcode Command Line Tools…"
  xcode-select --install
  echo
  echo "Wait for the system window to finish, then re-run this script."
  exit 0
fi

if ! command -v brew >/dev/null 2>&1; then
  say "Installing Homebrew… (sudo will be requested for /opt/homebrew)"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# --- Homebrew formulae (see Brewfile) ---------------------------------------
say "Installing formulae via brew bundle…"
brew bundle --file="$BREWFILE"

# --- node → prettier ---------------------------------------------------------
if ! command -v node >/dev/null 2>&1; then
  say "Installing node (Homebrew)…"
  brew install node
fi
say "Installing prettier (npm global)…"
npm install -g prettier

# --- dotnet → csharpier ------------------------------------------------------
if ! command -v dotnet >/dev/null 2>&1; then
  say "Installing the .NET SDK (cask)…"
  brew install --cask dotnet-sdk
fi
say "Installing csharpier (dotnet global tool)…"
dotnet tool install -g csharpier || true   # already installed ⇒ error ignored

# --- Flutter/Dart (dart format) ----------------------------------------------
if ! command -v dart >/dev/null 2>&1; then
  warn "dart not found — Flutter/Dart formatting needs the Flutter SDK."
  warn "Install it manually (flutter.dev), then re-run this script."
fi

# --- Configs → destinations --------------------------------------------------
say "Copying configuration files…"
if [[ -f "$HOME/.vimrc" ]] && ! cmp -s "$HOME/.vimrc" "$DIR/vimrc"; then
  cp "$HOME/.vimrc" "$HOME/.vimrc.bak.$(date +%Y%m%d%H%M%S)"
  say "Previous ~/.vimrc backed up as ~/.vimrc.bak.*"
fi
cp "$DIR/vimrc" "$HOME/.vimrc"

# --- PATH entries in ~/.zshrc (idempotent, line by line) ---------------------
add_path() {
  local line="$1"
  grep -qF -- "$line" "$HOME/.zshrc" 2>/dev/null || printf '%s\n' "$line" >> "$HOME/.zshrc"
}
[[ -d /opt/homebrew/bin ]] && add_path 'export PATH="/opt/homebrew/bin:$PATH"'
add_path 'export PATH="$PATH:$HOME/.dotnet/tools"'
add_path 'export PATH="$PATH:$HOME/.cargo/bin"'

# --- Final check -------------------------------------------------------------
say "Version check:"
for t in vim php-cs-fixer clang-format shfmt black zig prettier csharpier rustfmt xmllint dart; do
  if command -v "$t" >/dev/null 2>&1; then
    if [[ "$t" == "zig" ]]; then
      ver="$("$t" version 2>/dev/null | head -1)"
    else
      ver="$("$t" --version 2>/dev/null | head -1)"
    fi
    printf '  %-14s %s\n' "$t" "$ver"
  else
    printf '  %-14s (absent)\n' "$t"
  fi
done

echo
say "Done. Open a new terminal to apply the PATH."
