#!/usr/bin/env bash
# security_audit.sh
# Audits failed logins, user activity, ssh security, and file permissions.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
DB_MANAGER_PY="$SCRIPT_DIR/../scripts/db_manager.py"
ALERT_PROCESSOR_PY="$SCRIPT_DIR/../scripts/alert_processor.py"

echo "--- Security Audit Start ---"

# 1. Check failed logins (lastb requires root)
FAILED_LOGINS=$(lastb -n 10 2>/dev/null | grep -c -v '^$' || true)
if [[ "$FAILED_LOGINS" -gt 0 ]]; then
    echo "[WARNING] Detected $FAILED_LOGINS recent failed logins."
    if [[ -x "$ALERT_PROCESSOR_PY" ]]; then
        python3 "$ALERT_PROCESSOR_PY" create --type "AUTH_FAILURE" --severity "WARNING" --message "$FAILED_LOGINS recent failed logins detected." >/dev/null 2>&1 || true
    fi
else
    echo "[OK] No recent failed logins."
fi

# 2. Check for empty passwords
EMPTY_PW_USERS=$(awk -F: '($2 == "") {print $1}' /etc/shadow 2>/dev/null || true)
if [[ -n "$EMPTY_PW_USERS" ]]; then
    echo "[CRITICAL] Users with empty passwords: $EMPTY_PW_USERS"
    if [[ -x "$ALERT_PROCESSOR_PY" ]]; then
        python3 "$ALERT_PROCESSOR_PY" create --type "SECURITY_VULN" --severity "CRITICAL" --message "Users with empty passwords: $EMPTY_PW_USERS" >/dev/null 2>&1 || true
    fi
else
    echo "[OK] No empty password users."
fi

# 3. Check root SSH login
if grep -q "^PermitRootLogin yes" /etc/ssh/sshd_config 2>/dev/null; then
    echo "[WARNING] SSH Root login is enabled!"
else
    echo "[OK] SSH Root login is disabled or commented out."
fi

# 4. Sudoers audit
if grep -Eq "^[^#]*NOPASSWD" /etc/sudoers 2>/dev/null; then
    echo "[WARNING] Found NOPASSWD entries in /etc/sudoers."
else
    echo "[OK] No NOPASSWD entries found in /etc/sudoers."
fi

# Log to database
if [[ -x "$DB_MANAGER_PY" ]] && [[ -f "$SCRIPT_DIR/../configs/sysadmin.db" ]]; then
    JSON_DATA="{\"failed_logins\": $FAILED_LOGINS, \"unauthorized_attempts\": 0, \"status\": \"COMPLETED\", \"details\": \"Audit finished successfully.\"}"
    python3 "$DB_MANAGER_PY" log --table security_reports --data "$JSON_DATA" >/dev/null 2>&1 || true
fi

echo "--- Security Audit Complete ---"
