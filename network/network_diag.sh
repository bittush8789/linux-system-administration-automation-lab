#!/usr/bin/env bash
# network_diag.sh
# Checks DNS, ports, interfaces, and routing.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
ALERT_PROCESSOR_PY="$SCRIPT_DIR/../scripts/alert_processor.py"

echo "--- Network Diagnostics Start ---"

# 1. Check internet connectivity (DNS & Ping)
if ping -c 3 8.8.8.8 >/dev/null 2>&1; then
    echo "[OK] Internet connectivity (ICMP)."
else
    echo "[CRITICAL] No internet connectivity to 8.8.8.8!"
    if [[ -x "$ALERT_PROCESSOR_PY" ]]; then
        python3 "$ALERT_PROCESSOR_PY" create --type "NETWORK_DOWN" --severity "CRITICAL" --message "Cannot ping 8.8.8.8" >/dev/null 2>&1 || true
    fi
fi

if host google.com >/dev/null 2>&1; then
    echo "[OK] DNS Resolution."
else
    echo "[CRITICAL] DNS Resolution failing!"
fi

# 2. Check network interfaces
echo "[INFO] Network Interfaces State:"
ip -br link show

# 3. Default Gateway Check
GATEWAY=$(ip route | grep default || true)
if [[ -z "$GATEWAY" ]]; then
    echo "[WARNING] No default gateway found!"
else
    echo "[OK] Default Gateway: $GATEWAY"
fi

# 4. Check active ESTABLISHED connections
EST_CONN=$(ss -tun | grep -c ESTAB || true)
echo "[INFO] Active Established Connections: $EST_CONN"

echo "--- Network Diagnostics Complete ---"
