#!/usr/bin/env bash
# health_check.sh
# Monitors CPU, Memory, Disk, Swap, Load, and open ports.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
DB_MANAGER_PY="$SCRIPT_DIR/db_manager.py"
ALERT_PROCESSOR_PY="$SCRIPT_DIR/alert_processor.py"

# Thresholds
CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=85

# Get metrics
CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{print $1}')
CPU_USAGE=$(echo "100 - $CPU_IDLE" | bc 2>/dev/null || echo "0")
if [[ -z "$CPU_USAGE" ]]; then CPU_USAGE="0"; fi

MEM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
MEM_USED=$(free -m | awk '/Mem:/ {print $3}')
if [[ "$MEM_TOTAL" -gt 0 ]]; then
    MEM_USAGE=$(echo "scale=2; $MEM_USED / $MEM_TOTAL * 100" | bc -l)
else
    MEM_USAGE="0"
fi

DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')
LOAD_AVG=$(uptime | awk -F'load average:' '{print $2}' | xargs)
UPTIME=$(uptime -p)

# Port check (mock logic for demo, checking if ssh is open)
OPEN_PORTS=$(ss -tunlp | grep -c "LISTEN" || true)

STATUS="HEALTHY"

# Alerts
if (( $(echo "$CPU_USAGE > $CPU_THRESHOLD" | bc -l) )); then
    STATUS="WARNING"
    python3 "$ALERT_PROCESSOR_PY" create --type "CPU_HIGH" --severity "WARNING" --message "CPU usage is at ${CPU_USAGE}%"
fi

if (( $(echo "$MEM_USAGE > $MEM_THRESHOLD" | bc -l) )); then
    STATUS="WARNING"
    python3 "$ALERT_PROCESSOR_PY" create --type "MEM_HIGH" --severity "WARNING" --message "Memory usage is at ${MEM_USAGE}%"
fi

if [[ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]]; then
    STATUS="WARNING"
    python3 "$ALERT_PROCESSOR_PY" create --type "DISK_HIGH" --severity "CRITICAL" --message "Root disk usage is at ${DISK_USAGE}%"
fi

# Log to database
if [[ -x "$DB_MANAGER_PY" ]] && [[ -f "$SCRIPT_DIR/../configs/sysadmin.db" ]]; then
    JSON_DATA="{\"cpu_usage_percent\": $CPU_USAGE, \"memory_usage_percent\": $MEM_USAGE, \"disk_usage_percent\": $DISK_USAGE, \"load_average\": \"$LOAD_AVG\", \"status\": \"$STATUS\"}"
    python3 "$DB_MANAGER_PY" log --table health_reports --data "$JSON_DATA" >/dev/null 2>&1 || true
fi

echo "--- System Health ---"
echo "Status: $STATUS"
echo "CPU Usage: $CPU_USAGE%"
echo "Memory Usage: $MEM_USAGE%"
echo "Disk Usage (/): $DISK_USAGE%"
echo "Load Average: $LOAD_AVG"
echo "Uptime: $UPTIME"
echo "Open Listening Ports: $OPEN_PORTS"
