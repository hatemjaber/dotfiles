#!/usr/bin/env bash

# Exit immediately on command errors (-e), unset variables (-u),
# or failures inside a pipeline (-o pipefail)
set -euo pipefail

# Make globs (like id_*.pub) expand to nothing instead of a literal
# string if no matching files are found
shopt -s nullglob

SSH_DIR="$HOME/.ssh"

# Abort early if the .ssh directory doesn't exist
if [[ ! -d "$SSH_DIR" ]]; then
    echo "Error: $SSH_DIR does not exist." >&2
    exit 1
fi

# Helper function to apply permissions only if the target is a regular file
set_perm() {
    local mode="$1"
    local path="$2"

    # -f ensures we only touch regular files (skipping directories or broken symlinks)
    if [[ -f "$path" ]]; then
        chmod "$mode" "$path"
        echo "Set $mode on $path"
    else
        echo "Skipped (not found): $path"
    fi
}

# Lock down the .ssh directory so only the owner can read, write, or enter it
chmod 700 "$SSH_DIR"
echo "Set 700 on $SSH_DIR"

# Collect all public keys matching id_*.pub into an array
pub_keys=("$SSH_DIR"/id_*.pub)

if (( ${#pub_keys[@]} == 0 )); then
    echo "No id_*.pub keys found in $SSH_DIR"
else
    for pub_key in "${pub_keys[@]}"; do
        # Public keys can be world-readable, owner-writable
        set_perm 644 "$pub_key"

        # Strip the trailing .pub suffix to derive the matching private key path
        priv_key="${pub_key%.pub}"

        # Private keys must only be readable/writable by the owner
        set_perm 600 "$priv_key"
    done
fi

# Set permissions on standard SSH configuration and host files
set_perm 644 "$SSH_DIR/known_hosts"      # Public host fingerprints
set_perm 600 "$SSH_DIR/authorized_keys"  # Keys allowed to log into this account
set_perm 600 "$SSH_DIR/config"           # Restricts local users from reading host/key mappings