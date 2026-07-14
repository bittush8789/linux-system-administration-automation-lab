#!/usr/bin/env bash
# test_bash_scripts.sh
# Performs syntax and sanity checks on bash scripts

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
BASE_DIR="$(dirname "$SCRIPT_DIR")"

echo "--- Running Bash Script Tests ---"

SCRIPTS=(
    "scripts/user_management.sh"
    "scripts/health_check.sh"
    "scripts/service_manager.sh"
    "backup/backup_manager.sh"
    "security/security_audit.sh"
    "network/network_diag.sh"
    "scripts/log_analyzer.sh"
)

for script in "${SCRIPTS[@]}"; do
    FILE="$BASE_DIR/$script"
    if [[ ! -f "$FILE" ]]; then
        echo "[FAIL] Script $script not found!"
        exit 1
    fi
    
    # Check syntax
    if bash -n "$FILE"; then
        echo "[OK] $script syntax is valid."
    else
        echo "[FAIL] $script syntax error!"
        exit 1
    fi
done

echo "All Bash script tests passed successfully."
