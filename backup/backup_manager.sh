#!/usr/bin/env bash
# backup_manager.sh
# Performs directory, file, log, and configuration backups with compression and rotation.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
BACKUP_DIR="$(cd "$SCRIPT_DIR/../" &> /dev/null && pwd)/backup_data"
DB_MANAGER_PY="$SCRIPT_DIR/../scripts/db_manager.py"
MAX_BACKUPS=5

mkdir -p "$BACKUP_DIR"

log_backup() {
    local b_type="$1"
    local src="$2"
    local dest="$3"
    local status="$4"
    local size="$5"
    local details="$6"
    
    if [[ -x "$DB_MANAGER_PY" ]]; then
        python3 "$DB_MANAGER_PY" log --table backup_records --data "{\"backup_type\": \"$b_type\", \"source_path\": \"$src\", \"destination_path\": \"$dest\", \"status\": \"$status\", \"size_bytes\": $size, \"details\": \"$details\"}" >/dev/null 2>&1 || true
    fi
}

rotate_backups() {
    local prefix="$1"
    # Keep only the newest MAX_BACKUPS files
    # shellcheck disable=SC2012
    ls -1tr "$BACKUP_DIR/${prefix}_"*.tar.gz 2>/dev/null | head -n -"$MAX_BACKUPS" | xargs -d '\n' rm -f -- 2>/dev/null || true
}

usage() {
    echo "Usage: $0 [dir|file|logs|config] <source_path>"
    exit 1
}

if [[ $# -lt 2 ]]; then
    usage
fi

TYPE="$1"
SOURCE="$2"

if [[ ! -e "$SOURCE" ]]; then
    echo "Error: Source path $SOURCE does not exist."
    log_backup "$TYPE" "$SOURCE" "N/A" "FAILED" 0 "Source not found"
    exit 1
fi

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BASENAME=$(basename "$SOURCE")
DEST_FILE="$BACKUP_DIR/${TYPE}_${BASENAME}_${TIMESTAMP}.tar.gz"

echo "Starting $TYPE backup of $SOURCE..."

if tar -czf "$DEST_FILE" -C "$(dirname "$SOURCE")" "$BASENAME"; then
    SIZE=$(stat -c%s "$DEST_FILE" 2>/dev/null || stat -f%z "$DEST_FILE" 2>/dev/null)
    echo "Backup successful: $DEST_FILE"
    log_backup "$TYPE" "$SOURCE" "$DEST_FILE" "SUCCESS" "$SIZE" "Archived and compressed"
    rotate_backups "${TYPE}_${BASENAME}"
else
    echo "Backup failed."
    log_backup "$TYPE" "$SOURCE" "$DEST_FILE" "FAILED" 0 "Tar command failed"
    exit 1
fi
