#!/usr/bin/env bash
# Headless test entry point.
#   1. startup smoke: Neovim launches with the config and emits no error messages
#   2. indentation spec: resolved indent options per filetype
#   3. nix spec: language server, formatter and parser wiring
set -euo pipefail
cd "$(dirname "$0")/.."

echo "== startup smoke =="
startup_log="$(mktemp)"
nvim --headless -c 'quit' 2>&1 | tee "$startup_log"
if grep -Eq 'E[0-9]+:' "$startup_log"; then
  echo "FAIL: startup emitted errors" >&2
  rm -f "$startup_log"
  exit 1
fi
rm -f "$startup_log"
echo "ok   - startup clean"

echo
echo "== indentation spec =="
nvim --headless -c 'luafile tests/indentation_spec.lua'

echo
echo "== nix spec =="
nvim --headless -c 'luafile tests/nix_spec.lua'
