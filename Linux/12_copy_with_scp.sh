#!/usr/bin/env bash
# Copy a file or directory to a remote user's home directory with SCP.
set -euo pipefail

usage() {
  echo "Usage: $0 [source-file-or-directory username server-ip-or-hostname]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Source file/directory: " source_path
    read -r -p "Remote username: " username
    read -r -p "Remote server IP/hostname: " host
    ;;
  3)
    source_path=$1
    username=$2
    host=$3
    ;;
  *) usage ;;
esac

[[ -e $source_path ]] || { echo "Source not found: $source_path" >&2; exit 1; }
command -v scp >/dev/null 2>&1 || { echo "scp is not installed." >&2; exit 1; }

if [[ -d $source_path ]]; then
  scp -r -- "$source_path" "${username}@${host}:~/"
else
  scp -- "$source_path" "${username}@${host}:~/"
fi

echo "Copied to ${username}@${host}:~/"
