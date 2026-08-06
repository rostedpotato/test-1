#!/usr/bin/env bash
# Check a non-interactive SSH connection (for example, after installing a public key).
set -euo pipefail

usage() {
  echo "Usage: $0 <username> <server-ip-or-hostname>" >&2
  echo "Example: $0 deploy 203.0.113.10" >&2
  exit 1
}

[[ $# -eq 2 ]] || usage
username=$1
host=$2

if ssh -o BatchMode=yes -o ConnectTimeout=10 "${username}@${host}" 'exit'; then
  echo "SSH connection to ${username}@${host} succeeded."
else
  echo "SSH connection to ${username}@${host} failed." >&2
  exit 1
fi
