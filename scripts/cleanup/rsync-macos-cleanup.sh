#!/usr/bin/env bash
set -euo pipefail

# Find AppleDouble files that correspond to directories copied from macOS.
# Dry-run by default; pass --apply to delete matches.

START_DIR="${1:-.}"
APPLY=false
if [[ "${2:-}" == "--apply" || "${1:-}" == "--apply" ]]; then
  APPLY=true
  [[ "${1:-}" == "--apply" ]] && START_DIR="."
fi

matches=()
while IFS= read -r dir; do
  base_name=$(basename "$dir")
  parent_dir=$(dirname "$dir")
  dot_file="$parent_dir/._$base_name"
  [ -f "$dot_file" ] && matches+=("$dot_file")
done < <(find "$START_DIR" -type d)

if ((${#matches[@]} == 0)); then
  echo "No matching AppleDouble files found."
  exit 0
fi

printf '%s\n' "${matches[@]}"

if ! $APPLY; then
  echo "Dry run only. Re-run with --apply to delete these files."
  exit 0
fi

read -r -p "Delete the files listed above? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
for file in "${matches[@]}"; do
  rm "$file"
done
