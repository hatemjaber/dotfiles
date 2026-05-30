#!/usr/bin/env bash
set -euo pipefail

START_DIR="${1:-.}"
APPLY="${APPLY:-false}"

if [[ "${2:-}" == "--apply" ]]; then
  APPLY=true
fi

if ! $APPLY; then
  echo "Dry run: matching files under $START_DIR"
  find "$START_DIR" -type f \( -name ".DS_Store" -o -name "._DS_Store" \) -print
  echo "Run with --apply to delete these files."
else
  read -r -p "Delete .DS_Store and ._DS_Store files under $START_DIR? [y/N] " reply
  [[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
  find "$START_DIR" -type f \( -name ".DS_Store" -o -name "._DS_Store" \) -print -delete
fi
