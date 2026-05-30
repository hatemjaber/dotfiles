#!/usr/bin/env bash
set -euo pipefail

START_THRESHOLD="${START_THRESHOLD:-60}"
END_THRESHOLD="${END_THRESHOLD:-80}"
BATTERY="${BATTERY:-BAT0}"
BASE="/sys/class/power_supply/${BATTERY}"

[ -w "${BASE}/charge_control_start_threshold" ] || { echo "Cannot write start threshold for ${BATTERY}." >&2; exit 1; }
[ -w "${BASE}/charge_control_end_threshold" ] || { echo "Cannot write end threshold for ${BATTERY}." >&2; exit 1; }

echo "$START_THRESHOLD" > "${BASE}/charge_control_start_threshold"
echo "$END_THRESHOLD" > "${BASE}/charge_control_end_threshold"
