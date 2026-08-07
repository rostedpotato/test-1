#!/usr/bin/env bash
# Remove all authorized_keys entries containing a unique identifying string.
set -euo pipefail

usage() {
  echo "Usage: $0 [unique-key-string username]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Unique string from the public key: " needle
    read -r -p "Local username: " target_user
    ;;
  2)
    needle=$1
    target_user=$2
    ;;
  *) usage ;;
esac

[[ -n $needle ]] || { echo "Unique key string cannot be empty." >&2; exit 1; }
getent passwd "$target_user" >/dev/null || { echo "User not found: $target_user" >&2; exit 1; }

if (( EUID != 0 )) && [[ $(id -un) != "$target_user" ]]; then
  echo "Run as root when removing a key for another user." >&2
  exit 1
fi

home_dir=$(getent passwd "$target_user" | cut -d: -f6)
authorized_keys="$home_dir/.ssh/authorized_keys"
[[ -f $authorized_keys ]] || { echo "authorized_keys not found: $authorized_keys" >&2; exit 1; }

matches=$(grep -F -c -- "$needle" "$authorized_keys" || true)
if (( matches == 0 )); then
  echo "No key containing '$needle' was found."
  exit 0
fi

temp_file=$(mktemp "${authorized_keys}.tmp.XXXXXX")
trap 'rm -f -- "$temp_file"' EXIT

awk -v needle="$needle" 'index($0, needle) == 0' "$authorized_keys" > "$temp_file"
chown --reference="$authorized_keys" "$temp_file"
chmod --reference="$authorized_keys" "$temp_file"
mv -- "$temp_file" "$authorized_keys"
trap - EXIT

echo "Removed $matches key(s) from $authorized_keys."
