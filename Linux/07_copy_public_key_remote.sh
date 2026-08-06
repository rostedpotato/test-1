#!/usr/bin/env bash
# Install a public SSH key on a remote server. The remote account password may be requested once.
set -euo pipefail

usage() {
  echo "Usage: $0 <public-key-file> <username> <server-ip-or-hostname>" >&2
  echo "Example: $0 ~/.ssh/id_ed25519.pub deploy 203.0.113.10" >&2
  exit 1
}

[[ $# -eq 3 ]] || usage
public_key=$1
username=$2
host=$3

[[ -f $public_key ]] || { echo "Public key file not found: $public_key" >&2; exit 1; }
command -v ssh-copy-id >/dev/null 2>&1 || { echo "ssh-copy-id is not installed." >&2; exit 1; }

ssh-copy-id -i "$public_key" "${username}@${host}"
echo "Public key installed for ${username}@${host}."
