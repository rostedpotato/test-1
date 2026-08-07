#!/usr/bin/env bash
# Back up a directory and remove archives created by this script that are older than 7 days.
set -euo pipefail

usage() {
  echo "Usage: $0 [source-directory backup-directory]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Source directory: " source_dir
    read -r -p "Backup directory: " backup_dir
    ;;
  2)
    source_dir=$1
    backup_dir=$2
    ;;
  *) usage ;;
esac

[[ -d $source_dir ]] || { echo "Source directory not found: $source_dir" >&2; exit 1; }
mkdir -p "$backup_dir"

source_abs=$(realpath "$source_dir")
backup_abs=$(realpath "$backup_dir")
if [[ $backup_abs == "$source_abs" || $backup_abs == "$source_abs"/* ]]; then
  echo "Backup directory must not be inside the source directory." >&2
  exit 1
fi

source_name=$(basename "$source_abs")
archive="$backup_abs/${source_name}_$(date +%Y%m%d_%H%M%S).tar.gz"
tar -C "$(dirname "$source_abs")" -czf "$archive" "$source_name"
echo "Backup created: $archive"

echo "Removing ${source_name}_*.tar.gz backups older than 7 days:"
find "$backup_abs" -maxdepth 1 -type f -name "${source_name}_*.tar.gz" -mtime +7 -print -delete
