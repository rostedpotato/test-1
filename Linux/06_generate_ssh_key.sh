#!/usr/bin/env bash
# Generate an ED25519 SSH key pair in a directory chosen by the user.
set -euo pipefail

usage() {
  echo "Usage: $0 [output-directory] [key-name]" >&2
  echo "Run without arguments for interactive input." >&2
  exit 1
}

case $# in
  0)
    read -r -p "Output directory (for example /home/user/.ssh): " output_dir
    read -r -p "Key name [id_ed25519]: " key_name
    key_name=${key_name:-id_ed25519}
    ;;
  1)
    output_dir=$1
    key_name=id_ed25519
    ;;
  2)
    output_dir=$1
    key_name=$2
    ;;
  *) usage ;;
esac

output_dir=${output_dir/#\~/$HOME}

command -v ssh-keygen >/dev/null 2>&1 || { echo "ssh-keygen is not installed." >&2; exit 1; }
mkdir -p "$output_dir"
chmod 700 "$output_dir"

key_path="$output_dir/$key_name"
if [[ -e $key_path || -e $key_path.pub ]]; then
  echo "Key already exists: $key_path (refusing to overwrite it)" >&2
  exit 1
fi

# -N '' makes the script non-interactive. Set SSH_KEY_PASSPHRASE for a protected private key.
passphrase=${SSH_KEY_PASSPHRASE:-}
ssh-keygen -t ed25519 -f "$key_path" -N "$passphrase" -C "$(id -un)@$(hostname)-$(date +%F)"
chmod 600 "$key_path"
chmod 644 "$key_path.pub"

echo "Private key: $key_path"
echo "Public key : $key_path.pub"
