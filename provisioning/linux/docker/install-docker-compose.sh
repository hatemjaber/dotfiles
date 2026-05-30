#!/usr/bin/env bash
set -euo pipefail

# Manual legacy standalone Docker Compose installer. Prefer Docker's compose
# plugin from install-docker-ce.sh unless you specifically need docker-compose.

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script is Linux-only." >&2
  exit 1
fi
if (( EUID != 0 )); then
  echo "Run with sudo/root: sudo $0" >&2
  exit 1
fi

LATEST_VERSION=$(curl -fsSL https://api.github.com/repos/docker/compose/releases/latest | grep '"tag_name":' | cut -d '"' -f 4)
[ -n "$LATEST_VERSION" ] || { echo "Could not determine latest Docker Compose version." >&2; exit 1; }

read -r -p "Install docker-compose ${LATEST_VERSION} to /usr/local/bin/docker-compose? [y/N] " reply
[[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 1; }

curl -L "https://github.com/docker/compose/releases/download/${LATEST_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose
docker-compose --version
