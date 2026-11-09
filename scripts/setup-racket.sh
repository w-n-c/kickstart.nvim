#!/usr/bin/env bash
set -euo pipefail

echo "=== Racket & SICP Setup ==="

if ! command -v raco >/dev/null 2>&1; then
  echo "Error: 'raco' command not found. Please install Racket first." >&2
  exit 1
fi

echo "Installing sicp and racket-langserver via raco..."
raco pkg install --auto --skip-installed sicp racket-langserver

echo "Racket packages verified:"
raco pkg show | grep -E "sicp|racket-langserver"
echo "=== Done! Racket and Language Server are ready. ==="
