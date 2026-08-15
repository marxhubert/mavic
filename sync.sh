#!/usr/bin/env bash
# sync.sh — copies local configs back to the repo sources.
#
# Usage:  ./sync.sh
# Run it after editing ~/.vimrc, then commit the changes.

set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cp "$HOME/.vimrc" "$DIR/vimrc"

echo "Sources synced:"
echo "  $DIR/vimrc"
echo
echo "Review and commit:  git diff && git commit -am '…'"
