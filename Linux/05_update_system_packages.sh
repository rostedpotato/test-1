#!/usr/bin/env bash
# Update packages with the package manager available on this Linux system.
set -uo pipefail

log_file="${LOG_FILE:-./system_update_$(date +%Y%m%d_%H%M%S).log}"
mkdir -p "$(dirname "$log_file")"
exec > >(tee -a "$log_file") 2>&1

if (( EUID == 0 )); then
  elevate=()
elif command -v sudo >/dev/null 2>&1; then
  elevate=(sudo)
else
  echo "Run this script as root, or install and configure sudo." >&2
  exit 1
fi

echo "System update started: $(date --iso-8601=seconds)"

if command -v apt-get >/dev/null 2>&1; then
  "${elevate[@]}" apt-get update && "${elevate[@]}" apt-get upgrade -y
elif command -v dnf >/dev/null 2>&1; then
  "${elevate[@]}" dnf upgrade -y
elif command -v yum >/dev/null 2>&1; then
  "${elevate[@]}" yum update -y
elif command -v pacman >/dev/null 2>&1; then
  "${elevate[@]}" pacman -Syu --noconfirm
elif command -v zypper >/dev/null 2>&1; then
  "${elevate[@]}" zypper refresh && "${elevate[@]}" zypper update -y
else
  echo "No supported package manager found (apt, dnf, yum, pacman, zypper)." >&2
  exit 1
fi

status=$?
if (( status == 0 )); then
  echo "System update completed successfully: $(date --iso-8601=seconds)"
else
  echo "System update failed with exit code $status: $(date --iso-8601=seconds)" >&2
fi
echo "Log file: $log_file"
exit "$status"
