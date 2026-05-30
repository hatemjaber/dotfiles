#!/usr/bin/env bash
set -euo pipefail

# Destructive Docker removal script. Manual only; bootstrap.sh does not run this.

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is Linux-only." >&2
  exit 1
fi
if ! command -v apt >/dev/null 2>&1; then
  echo "apt is required; this script targets Ubuntu/Debian-style systems." >&2
  exit 1
fi
if (( EUID != 0 )); then
  echo "Run with sudo/root: sudo $0 [target-user]" >&2
  exit 1
fi

TARGET_USER="${1:-${SUDO_USER:-}}"

echo "This will remove Docker packages and Docker apt repository files."
echo "It will also remove /usr/local/bin/docker-compose if present."
read -r -p "Continue? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }

apt remove docker docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y || true
rm -f /etc/apt/sources.list.d/docker.list
rm -f /etc/apt/keyrings/docker.gpg
rm -f /usr/local/bin/docker-compose

if [[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]] && getent group docker >/dev/null; then
  gpasswd -d "$TARGET_USER" docker || true
fi

echo "Docker removal completed. Images/containers under /var/lib/docker were not removed."
