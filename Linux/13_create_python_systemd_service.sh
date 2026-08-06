#!/usr/bin/env bash
# Create and start a simple Python systemd service.
set -euo pipefail

usage() {
  echo "Usage: sudo $0 <service-name> [install-directory] [run-as-user]" >&2
  echo "Example: sudo $0 parkee-heartbeat /opt/parkee-heartbeat deploy" >&2
  exit 1
}

(( $# >= 1 && $# <= 3 )) || usage
service_name=$1
install_dir=${2:-"/opt/$service_name"}
run_as_user=${3:-${SUDO_USER:-root}}

[[ $service_name =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Service name may contain only letters, numbers, _ and -." >&2; exit 1; }
getent passwd "$run_as_user" >/dev/null || { echo "User not found: $run_as_user" >&2; exit 1; }

if (( EUID != 0 )); then
  command -v sudo >/dev/null 2>&1 || { echo "Run this script as root." >&2; exit 1; }
  exec sudo "$0" "$@"
fi

python_file="$install_dir/app.py"
unit_file="/etc/systemd/system/${service_name}.service"

install -d -m 755 -o "$run_as_user" -g "$(id -gn "$run_as_user")" "$install_dir"
cat > "$python_file" <<'PYTHON'
#!/usr/bin/env python3
"""A small heartbeat service created for the PARKEE technical test."""
from datetime import datetime, timezone
import time

while True:
    print(f"heartbeat: {datetime.now(timezone.utc).isoformat()}", flush=True)
    time.sleep(60)
PYTHON
chown "$run_as_user:$(id -gn "$run_as_user")" "$python_file"
chmod 755 "$python_file"

cat > "$unit_file" <<UNIT
[Unit]
Description=Simple Python service: $service_name
After=network.target

[Service]
Type=simple
User=$run_as_user
WorkingDirectory=$install_dir
ExecStart=/usr/bin/python3 $python_file
Restart=on-failure
RestartSec=5
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
UNIT

systemctl daemon-reload
systemctl enable --now "$service_name"
echo "Service created and started: $service_name"
echo "Check status with: systemctl status $service_name"
echo "View logs with: journalctl -u $service_name -f"
