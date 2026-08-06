#!/usr/bin/env bash
# Configure a static IPv4 address on eth0 with Netplan.
set -euo pipefail

usage() {
  echo "Usage: sudo $0 [--try]" >&2
  echo "  --try  Apply with 'netplan try' so it automatically rolls back unless confirmed." >&2
  exit 1
}

mode=apply
[[ $# -le 1 ]] || usage
if [[ ${1:-} == --try ]]; then
  mode=try
elif [[ $# -eq 1 ]]; then
  usage
fi

command -v netplan >/dev/null 2>&1 || { echo "netplan is not installed." >&2; exit 1; }
command -v ip >/dev/null 2>&1 || { echo "ip command is not installed." >&2; exit 1; }
ip link show eth0 >/dev/null 2>&1 || { echo "Network interface eth0 was not found." >&2; exit 1; }

if (( EUID != 0 )); then
  command -v sudo >/dev/null 2>&1 || { echo "Run this script as root." >&2; exit 1; }
  exec sudo "$0" "$@"
fi

netplan_file=/etc/netplan/99-parkee-static-eth0.yaml
if [[ -f $netplan_file ]]; then
  backup_file="${netplan_file}.bak.$(date +%Y%m%d_%H%M%S)"
  cp -p -- "$netplan_file" "$backup_file"
  echo "Existing configuration backed up to: $backup_file"
fi

cat > "$netplan_file" <<'YAML'
network:
  version: 2
  renderer: networkd
  ethernets:
    eth0:
      addresses:
        - 192.168.1.100/24
      routes:
        - to: default
          via: 192.168.1.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
YAML
chmod 600 "$netplan_file"

netplan generate
if [[ $mode == try ]]; then
  echo "Applying safely with netplan try. Confirm from the local console if prompted."
  netplan try
else
  echo "Applying Netplan configuration. This can interrupt an active remote connection."
  netplan apply
fi

echo "Netplan configuration completed: $netplan_file"
