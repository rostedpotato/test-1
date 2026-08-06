#!/usr/bin/env bash
# Copy a file or directory to a remote user's home directory with rsync.
set -euo pipefail

usage() {
  echo "Usage: $0 <source-file-or-directory> <username> <server-ip-or-hostname>" >&2
  echo "Example: $0 ./release deploy 203.0.113.10" >&2
  exit 1
}

[[ $# -eq 3 ]] || usage
source_path=$1
username=$2
host=$3

[[ -e $source_path ]] || { echo "Source not found: $source_path" >&2; exit 1; }
command -v rsync >/dev/null 2>&1 || { echo "rsync is not installed." >&2; exit 1; }

rsync -avz -- "$source_path" "${username}@${host}:~/"
echo "Copied to ${username}@${host}:~/"
