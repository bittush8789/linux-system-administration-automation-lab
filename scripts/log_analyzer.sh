#!/usr/bin/env bash
# log_analyzer.sh
# Analyzes syslog and auth logs for errors and unauthorized access.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
ALERT_PROCESSOR_PY="$SCRIPT_DIR/alert_processor.py"

# OS log paths can vary (Ubuntu: /var/log/syslog, RHEL: /var/log/messages)
if [[ -f /var/log/syslog ]]; then
    SYSLOG="/var/log/syslog"
elif [[ -f /var/log/messages ]]; then
    SYSLOG="/var/log/messages"
else
    SYSLOG=""
fi

if [[ -f /var/log/auth.log ]]; then
    AUTHLOG="/var/log/auth.log"
elif [[ -f /var/log/secure ]]; then
    AUTHLOG="/var/log/secure"
else
    AUTHLOG=""
fi

echo "--- Log Analysis Start ---"

# 1. Search for system errors
if [[ -n "$SYSLOG" ]]; then
    ERRORS=$(grep -i -E "error|critical|fatal" "$SYSLOG" | tail -n 10 || true)
    if [[ -n "$ERRORS" ]]; then
        echo "[WARNING] Found errors in $SYSLOG:"
        echo "$ERRORS"
    else
        echo "[OK] No recent errors in $SYSLOG."
    fi
else
    echo "[INFO] Syslog not found on this system."
fi

# 2. Search for failed SSH logins
if [[ -n "$AUTHLOG" ]]; then
    FAILED_SSH=$(grep "Failed password" "$AUTHLOG" | tail -n 10 || true)
    if [[ -n "$FAILED_SSH" ]]; then
        echo "[WARNING] Found failed SSH attempts in $AUTHLOG:"
        echo "$FAILED_SSH"
        if [[ -x "$ALERT_PROCESSOR_PY" ]]; then
            python3 "$ALERT_PROCESSOR_PY" create --type "SSH_BRUTE_FORCE" --severity "WARNING" --message "Detected failed SSH attempts in log." >/dev/null 2>&1 || true
        fi
    else
        echo "[OK] No recent failed SSH attempts in $AUTHLOG."
    fi
else
    echo "[INFO] Auth log not found on this system."
fi

echo "--- Log Analysis Complete ---"
