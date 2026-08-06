#!/usr/bin/env bash
# Log CPU usage when the measured average over one minute is above 75 percent.
set -euo pipefail

usage() {
  echo "Usage: $0 [log-file] [--once]" >&2
  echo "Example: $0 /var/log/cpu-monitor.log" >&2
  exit 1
}

log_file=./cpu_monitor.log
run_once=false
for argument in "$@"; do
  case $argument in
    --once) run_once=true ;;
    -*) usage ;;
    *) log_file=$argument ;;
  esac
done

mkdir -p "$(dirname "$log_file")"

cpu_snapshot() {
  local user nice system idle iowait irq softirq steal guest guest_nice total idle_all
  read -r _ user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
  idle_all=$((idle + iowait))
  total=$((user + nice + system + idle + iowait + irq + softirq + steal))
  printf '%s %s\n' "$idle_all" "$total"
}

echo "CPU monitor started. Press Ctrl+C to stop."
while true; do
  read -r idle_before total_before < <(cpu_snapshot)
  sleep 60
  read -r idle_after total_after < <(cpu_snapshot)

  idle_delta=$((idle_after - idle_before))
  total_delta=$((total_after - total_before))
  (( total_delta > 0 )) || continue
  usage_percent=$(awk -v idle="$idle_delta" -v total="$total_delta" 'BEGIN { printf "%.2f", (1 - idle / total) * 100 }')

  if awk -v usage="$usage_percent" 'BEGIN { exit !(usage > 75) }'; then
    message="$(date --iso-8601=seconds) CPU usage over the last minute: ${usage_percent}%"
    printf '%s\n' "$message" | tee -a "$log_file"
  else
    echo "$(date --iso-8601=seconds) CPU usage: ${usage_percent}%"
  fi

  "$run_once" && break
done
