#!/usr/bin/env bash
# Continuously monitor disk usage every 10 minutes and send Discord webhook alerts.
set -euo pipefail

usage() {
  echo "Usage: $0 [threshold-percent] [check-interval-seconds]" >&2
  echo "Example: $0 80 600" >&2
  exit 1
}

[[ $# -le 2 ]] || usage

if [[ $# -ge 1 ]]; then
  threshold=$1
else
  read -r -p "Disk threshold percentage [80]: " threshold
  threshold=${threshold:-80}
fi

# Interval pemeriksaan dalam detik (Default: 600 detik = 10 menit)
interval=${2:-600}

[[ $threshold =~ ^[0-9]{1,3}$ ]] && (( threshold >= 1 && threshold <= 100 )) || { echo "Threshold must be 1-100." >&2; exit 1; }
[[ $interval =~ ^[0-9]+$ ]] && (( interval >= 1 )) || { echo "Interval must be a positive integer in seconds." >&2; exit 1; }

webhook_url=${WEBHOOK_URL:-}
if [[ -z $webhook_url ]]; then
  read -r -p "Discord webhook URL: " webhook_url
fi

[[ -n $webhook_url ]] || { echo "Webhook URL cannot be empty." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is not installed." >&2; exit 1; }

echo "Disk monitor started (Threshold: ${threshold}%, Interval: ${interval}s). Press Ctrl+C to stop."

while true; do
  alerts=0
  timestamp=$(date --iso-8601=seconds)

  while IFS= read -r line; do
    usage_percent=$(awk '{gsub(/%/, "", $5); print $5}' <<< "$line")
    mount_point=$(awk '{print $6}' <<< "$line")

    if (( usage_percent > threshold )); then
      message="Disk alert on $(hostname) at ${timestamp}: ${mount_point} is at ${usage_percent}% (threshold: ${threshold}%)."
      curl --fail --silent --show-error \
        -X POST -H 'Content-Type: application/json' \
        --data "{\"content\":\"$message\"}" "$webhook_url"
      echo "$message"
      ((alerts += 1))
    fi
  done < <(df -P -x tmpfs -x devtmpfs | tail -n +2)

  if (( alerts == 0 )); then
    echo "[$timestamp] All monitored disks are at or below ${threshold}%."
  fi

  sleep "$interval"
done
