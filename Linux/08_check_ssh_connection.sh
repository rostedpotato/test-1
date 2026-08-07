#!/usr/bin/env bash
# Check a non-interactive SSH connection (for example, after installing a public key).
set -euo pipefail

usage() {
  echo "Usage: $0 [username server-ip-or-hostname]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Remote username: " username
    read -r -p "Remote server IP/hostname: " host
    ;;
  2)
    username=$1
    host=$2
    ;;
  *) usage ;;
esac

if ssh -o BatchMode=yes -o ConnectTimeout=10 "${username}@${host}" 'exit'; then
  echo "SSH connection to ${username}@${host} succeeded."
else
  echo "SSH connection to ${username}@${host} failed." >&2
  exit 1
fi
