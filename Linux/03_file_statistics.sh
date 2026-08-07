#!/usr/bin/env bash
# Print line, word, and character counts for text files below a directory.
set -euo pipefail

usage() {
  echo "Usage: $0 [directory]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0) read -r -p "Directory: " directory ;;
  1) directory=$1 ;;
  *) usage ;;
esac

[[ -d $directory ]] || { echo "Directory not found: $directory" >&2; exit 1; }
directory=$(realpath "$directory")

printf '%-45s %12s %12s %12s\n' "FILE" "LINES" "WORDS" "CHARACTERS"
printf '%-45s %12s %12s %12s\n' "---------------------------------------------" "------------" "------------" "------------"

found=0
while IFS= read -r -d '' file; do
  # grep -I treats files containing NUL bytes as binary. Empty files are text too.
  if [[ -s $file ]] && ! LC_ALL=C grep -Iq . "$file"; then
    continue
  fi

  read -r lines words characters _ < <(LC_ALL=C wc -l -w -m -- "$file")
  relative=${file#"$directory"/}
  printf '%-45s %12d %12d %12d\n' "$relative" "$lines" "$words" "$characters"
  found=1
done < <(find "$directory" -type f -print0)

(( found == 1 )) || echo "No text files found."
