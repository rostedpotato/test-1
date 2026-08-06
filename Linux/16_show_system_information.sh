#!/usr/bin/env bash
# Display basic system information.
set -euo pipefail

logged_in_users=$(who | awk '{print $1}' | sort -u | wc -l)

echo "Hostname        : $(hostname)"
echo "Current time    : $(date --iso-8601=seconds)"
echo "Logged-in users : $logged_in_users"
