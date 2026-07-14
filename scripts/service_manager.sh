#!/usr/bin/env bash
# service_manager.sh
# Manages services and can auto-restart failed ones.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
ALERT_PROCESSOR_PY="$SCRIPT_DIR/alert_processor.py"

usage() {
    echo "Usage: $0 [start|stop|restart|status|auto-restart] <service_name>"
    exit 1
}

if [[ $# -lt 2 ]]; then
    usage
fi

ACTION="$1"
SERVICE="$2"

check_service_exists() {
    if ! systemctl list-unit-files | grep -q "^${SERVICE}.service"; then
        echo "Error: Service '$SERVICE' not found."
        exit 1
    fi
}

log_and_alert() {
    local msg="$1"
    echo "$msg"
    if [[ -x "$ALERT_PROCESSOR_PY" ]]; then
        python3 "$ALERT_PROCESSOR_PY" create --type "SERVICE_EVENT" --severity "WARNING" --message "$msg" >/dev/null 2>&1 || true
    fi
}

case "$ACTION" in
    start)
        systemctl start "$SERVICE"
        echo "Service $SERVICE started."
        ;;
    stop)
        systemctl stop "$SERVICE"
        echo "Service $SERVICE stopped."
        ;;
    restart)
        systemctl restart "$SERVICE"
        echo "Service $SERVICE restarted."
        ;;
    status)
        systemctl status "$SERVICE" --no-pager || true
        ;;
    auto-restart)
        # Check if service is active, if not restart it
        if ! systemctl is-active --quiet "$SERVICE"; then
            log_and_alert "Service $SERVICE is down. Attempting auto-restart."
            systemctl restart "$SERVICE"
            sleep 2
            if systemctl is-active --quiet "$SERVICE"; then
                log_and_alert "Successfully auto-restarted $SERVICE."
            else
                log_and_alert "CRITICAL: Failed to auto-restart $SERVICE."
            fi
        else
            echo "Service $SERVICE is running normally."
        fi
        ;;
    *)
        usage
        ;;
esac
