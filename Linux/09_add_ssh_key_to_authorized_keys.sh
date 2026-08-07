#!/usr/bin/env bash
# Add a public key to a local user's authorized_keys without creating duplicates.
set -euo pipefail

usage() {
  echo "Usage: $0 [public-key-file username]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Public key file: " public_key_file
    read -r -p "Local username: " target_user
    ;;
  2)
    public_key_file=$1
    target_user=$2
    ;;
  *) usage ;;
esac

[[ -f $public_key_file ]] || { echo "Public key file not found: $public_key_file" >&2; exit 1; }
getent passwd "$target_user" >/dev/null || { echo "User not found: $target_user" >&2; exit 1; }

if (( EUID != 0 )) && [[ $(id -un) != "$target_user" ]]; then
  echo "Run as root when adding a key for another user." >&2
  exit 1
fi

home_dir=$(getent passwd "$target_user" | cut -d: -f6)
group_name=$(id -gn "$target_user")
ssh_dir="$home_dir/.ssh"
authorized_keys="$ssh_dir/authorized_keys"

install -d -m 700 -o "$target_user" -g "$group_name" "$ssh_dir"
touch "$authorized_keys"
chown "$target_user:$group_name" "$authorized_keys"
chmod 600 "$authorized_keys"

key=$(<"$public_key_file")
[[ -n $key ]] || { echo "Public key file is empty." >&2; exit 1; }

if grep -qxF -- "$key" "$authorized_keys"; then
  echo "Key already exists in $authorized_keys."
else
  printf '%s\n' "$key" >> "$authorized_keys"
  echo "Key added to $authorized_keys."
fi
