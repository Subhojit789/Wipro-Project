#!/usr/bin/env bash
set -euo pipefail
trap 'echo "$(date) [ERROR] Unexpected failure at line $LINENO" >> "$LOGFILE"' ERR

SRC_DIRS=("/etc" "/home")
DEST_DIR="/var/backups/my_maintenance"
KEEP=5
LOGFILE="$HOME/.maintenance/backup.log"
DATE=$(date +'%Y-%m-%d_%H-%M-%S')
ARCHIVE="$DEST_DIR/backup_$DATE.tar.gz"

mkdir -p "$DEST_DIR" "$(dirname "$LOGFILE")"

log(){ echo "$(date) [INFO] $*" | tee -a "$LOGFILE"; }

log "Starting backup..."
if tar -czf "$ARCHIVE" "${SRC_DIRS[@]}"; then
  log "Backup created: $ARCHIVE"
else
  log "Backup failed!"
  exit 1
fi

cd "$DEST_DIR"
ls -1t backup_*.tar.gz | tail -n +$((KEEP+1)) | xargs -r rm -v >>"$LOGFILE" 2>&1
log "Backup rotation complete (kept $KEEP backups)"
log "Backup finished successfully."
