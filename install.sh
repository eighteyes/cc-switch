#!/usr/bin/env bash
# install.sh
# Install cc-switch binary and print shell integration instructions.
# Responsibilities:
#   - Symlink bin/cc-switch into a PATH directory
#   - Verify keyring backend availability
#   - Print a ready-to-run one-liner to enable the shell function

set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BIN_SRC="$REPO_DIR/bin/cc-switch"

PREFIX="${PREFIX:-$HOME/.local}"
BIN_DEST="$PREFIX/bin/cc-switch"

mkdir -p "$PREFIX/bin"
chmod +x "$BIN_SRC"

if [[ -e "$BIN_DEST" || -L "$BIN_DEST" ]]; then
  rm "$BIN_DEST"
fi
ln -s "$BIN_SRC" "$BIN_DEST"
echo "Linked: $BIN_DEST -> $BIN_SRC"

case "$(uname -s)" in
  Darwin)
    echo "Backend: security (macOS Keychain)" ;;
  Linux)
    if command -v secret-tool >/dev/null 2>&1; then
      echo "Backend: secret-tool (libsecret)"
    else
      echo "WARNING: secret-tool not found." >&2
      echo "  Debian/Ubuntu: sudo apt install libsecret-tools" >&2
      echo "  Fedora:        sudo dnf install libsecret" >&2
      echo "  Arch:          sudo pacman -S libsecret" >&2
    fi ;;
  *)
    echo "WARNING: unsupported OS: $(uname -s)" >&2 ;;
esac

RC_LINE='eval "$(cc-switch shell-init)"'

# Detect the user's shell rc file for a copy-paste one-liner.
case "${SHELL##*/}" in
  zsh)  RC_FILE="$HOME/.zshrc" ;;
  bash) RC_FILE="$HOME/.bashrc" ;;
  *)    RC_FILE="$HOME/.zshrc" ;;
esac

cat <<EOF

Next step — enable the shell function.

  Add this line to your ~/.zshrc or ~/.bashrc (pick your spot):

    $RC_LINE

  Or append it to $RC_FILE right now:

    echo '$RC_LINE' >> "$RC_FILE"

Then reload your shell and try:

  cc-switch add work
  cc-switch use work
  cc-switch current
EOF
