#!/usr/bin/env bash
set -euo pipefail

# Linux Docker CE provisioning. Manual script; bootstrap.sh does not run this.
# Supports Ubuntu/Debian-style apt systems.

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
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
  echo "Could not determine non-root target user. Pass it explicitly: sudo $0 <user>" >&2
  exit 1
fi

read -r -p "Install Docker CE and add user '$TARGET_USER' to docker group? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }

apt update
apt install ca-certificates curl gnupg lsb-release -y

install -m 0755 -d /etc/apt/keyrings
if [ ! -f /etc/apt/keyrings/docker.gpg ]; then
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  chmod a+r /etc/apt/keyrings/docker.gpg
fi

if [ ! -f /etc/apt/sources.list.d/docker.list ]; then
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" > /etc/apt/sources.list.d/docker.list
fi

apt update
apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin -y

getent group docker >/dev/null || groupadd docker
usermod -aG docker "$TARGET_USER"

echo "Docker installation completed. Log out/in for docker group membership to apply."
