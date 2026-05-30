#!/usr/bin/env bash
set -euo pipefail

# Linux battery threshold systemd provisioning. Manual only.
# Intended for laptops exposing charge_control_*_threshold under /sys.

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is Linux-only." >&2
  exit 1
fi
if (( EUID != 0 )); then
  echo "Run with sudo/root: sudo $0" >&2
  exit 1
fi
if [ ! -e /sys/class/power_supply/BAT0/charge_control_start_threshold ] || [ ! -e /sys/class/power_supply/BAT0/charge_control_end_threshold ]; then
  echo "BAT0 charge threshold controls were not found on this host." >&2
  exit 1
fi

SERVICE_DIR="/etc/systemd/system"
SERVICE_FILE="battery_thresholds.service"
SCRIPT_DIR="/usr/local/bin"
SCRIPT_FILE="set_battery_thresholds.sh"
CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" >/dev/null 2>&1 && pwd)"

read -r -p "Install battery threshold service to systemd and start it? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }

install -m 0755 "$CURRENT_DIR/$SCRIPT_FILE" "$SCRIPT_DIR/$SCRIPT_FILE"
install -m 0644 "$CURRENT_DIR/$SERVICE_FILE" "$SERVICE_DIR/$SERVICE_FILE"

systemctl daemon-reload
systemctl enable "$SERVICE_FILE"
systemctl start "$SERVICE_FILE"
systemctl status "$SERVICE_FILE"

echo "Setup completed."
