#!/usr/bin/env bash
# Configure IPv4 iptables: allow all outbound traffic, allow inbound 22/80/443, reject other inbound traffic.
set -euo pipefail

usage() {
  echo "Usage: sudo $0 [--dry-run]" >&2
  exit 1
}

dry_run=false
[[ $# -le 1 ]] || usage
if [[ ${1:-} == --dry-run ]]; then
  dry_run=true
elif [[ $# -eq 1 ]]; then
  usage
fi

if systemctl is-active --quiet firewalld 2>/dev/null; then
  echo "Warning: firewalld is active and may conflict with direct iptables rules." >&2
  echo "Consider: sudo systemctl stop firewalld && sudo systemctl disable firewalld" >&2
  exit 1
fi

command -v iptables >/dev/null 2>&1 || { echo "iptables is not installed." >&2; exit 1; }
if (( EUID != 0 )); then
  command -v sudo >/dev/null 2>&1 || { echo "Run this script as root." >&2; exit 1; }
  exec sudo "$0" "$@"
fi

run() {
  if "$dry_run"; then
    printf 'Would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

if command -v iptables-save >/dev/null 2>&1 && ! "$dry_run"; then
  backup="/root/iptables.backup.$(date +%Y%m%d_%H%M%S)"
  iptables-save > "$backup"
  echo "Existing rules backed up to: $backup"
fi

run iptables -P INPUT ACCEPT
run iptables -P FORWARD DROP
run iptables -P OUTPUT ACCEPT
run iptables -F
run iptables -X
run iptables -A INPUT -i lo -j ACCEPT
run iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
run iptables -A INPUT -p tcp --dport 22 -j ACCEPT
run iptables -A INPUT -p tcp --dport 80 -j ACCEPT
run iptables -A INPUT -p tcp --dport 443 -j ACCEPT
run iptables -A INPUT -j REJECT --reject-with icmp-port-unreachable

echo "Firewall rules configured. IPv6 is not modified by this script."
