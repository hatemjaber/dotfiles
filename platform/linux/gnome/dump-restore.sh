#!/usr/bin/env bash
set -euo pipefail

# Manual GNOME dconf dump/restore helper.

command -v dconf >/dev/null 2>&1 || { echo "dconf is required." >&2; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"
BACKUP_FILE="${1:-$SCRIPT_DIR/settings-backup.txt}"

cat <<EOF
Do you want to:
1. Dump GNOME settings to $BACKUP_FILE
2. Restore GNOME settings from $BACKUP_FILE
EOF
read -r -p "Enter your choice (1/2): " choice

case "$choice" in
  1)
    echo "Dumping GNOME settings to $BACKUP_FILE..."
    dconf dump / > "$BACKUP_FILE"
    echo "Done."
    ;;
  2)
    [ -f "$BACKUP_FILE" ] || { echo "Backup file not found: $BACKUP_FILE" >&2; exit 1; }
    read -r -p "Restore GNOME settings from $BACKUP_FILE? [y/N] " reply
    [[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }
    dconf load / < "$BACKUP_FILE"
    echo "Done."
    ;;
  *)
    echo "Invalid choice." >&2
    exit 1
    ;;
esac
