#!/usr/bin/env bash
# Start, stop, or show the status of a systemd service.
set -euo pipefail

usage() {
  echo "Usage: $0 <start|stop|status> <service-name>" >&2
  echo "Example: sudo $0 status nginx" >&2
  exit 1
}

[[ $# -eq 2 ]] || usage
action=$1
service=$2

case $action in
  start|stop|status) ;;
  *) usage ;;
esac

command -v systemctl >/dev/null 2>&1 || { echo "systemctl is not available." >&2; exit 1; }

if (( EUID == 0 )); then
  systemctl "$action" "$service"
elif command -v sudo >/dev/null 2>&1; then
  sudo systemctl "$action" "$service"
else
  echo "Run this script as root, or install and configure sudo." >&2
  exit 1
fi
