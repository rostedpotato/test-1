#!/usr/bin/env bash
# Install a public SSH key on a remote server. The remote account password may be requested once.
set -euo pipefail

usage() {
  echo "Usage: $0 [public-key-file username server-ip-or-hostname]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Public key file: " public_key
    read -r -p "Remote username: " username
    read -r -p "Remote server IP/hostname: " host
    ;;
  3)
    public_key=$1
    username=$2
    host=$3
    ;;
  *) usage ;;
esac

[[ -f $public_key ]] || { echo "Public key file not found: $public_key" >&2; exit 1; }
command -v ssh-copy-id >/dev/null 2>&1 || { echo "ssh-copy-id is not installed." >&2; exit 1; }

ssh-copy-id -i "$public_key" "${username}@${host}"
echo "Public key installed for ${username}@${host}."
