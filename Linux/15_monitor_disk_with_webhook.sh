#!/usr/bin/env bash
# Send a Slack-compatible webhook alert for disks used above a threshold.
set -euo pipefail

usage() {
  echo "Usage: WEBHOOK_URL=<url> $0 [threshold-percent]" >&2
  echo "Example: WEBHOOK_URL=https://hooks.slack.com/... $0 80" >&2
  exit 1
}

[[ $# -le 1 ]] || usage
threshold=${1:-80}
[[ $threshold =~ ^[0-9]{1,3}$ ]] && (( threshold >= 1 && threshold <= 100 )) || { echo "Threshold must be 1-100." >&2; exit 1; }
webhook_url=${WEBHOOK_URL:-}
[[ -n $webhook_url ]] || { echo "Set WEBHOOK_URL to a Slack-compatible incoming webhook URL." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is not installed." >&2; exit 1; }

alerts=0
while IFS= read -r line; do
  usage_percent=$(awk '{gsub(/%/, "", $5); print $5}' <<< "$line")
  mount_point=$(awk '{print $6}' <<< "$line")

  if (( usage_percent > threshold )); then
    message="Disk alert on $(hostname): ${mount_point} is at ${usage_percent}% (threshold: ${threshold}%)."
    curl --fail --silent --show-error \
      -X POST -H 'Content-Type: application/json' \
      --data "{\"text\":\"$message\"}" "$webhook_url"
    echo "$message"
    ((alerts += 1))
  fi
done < <(df -P -x tmpfs -x devtmpfs | tail -n +2)

(( alerts > 0 )) || echo "All monitored disks are at or below ${threshold}%."
