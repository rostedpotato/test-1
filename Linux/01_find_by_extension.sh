#!/usr/bin/env bash
# Search all files with an extension below a directory.
set -euo pipefail

usage() {
  echo "Usage: $0 [directory extension]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Directory: " directory
    read -r -p "Extension (for example txt): " extension
    ;;
  2)
    directory=$1
    extension=$2
    ;;
  *) usage ;;
esac

extension=${extension#.} # Allow both "txt" and ".txt".

[[ -d $directory ]] || { echo "Directory not found: $directory" >&2; exit 1; }
[[ -n $extension ]] || { echo "Extension cannot be empty." >&2; exit 1; }

mapfile -d '' files < <(find "$directory" -type f -iname "*.${extension}" -printf '%P\0' | sort -z)

if (( ${#files[@]} == 0 )); then
  echo "No .${extension} files found in: $directory"
  exit 0
fi

printf 'Files with extension .%s:\n' "$extension"
printf '%s\n' "${files[@]}"

