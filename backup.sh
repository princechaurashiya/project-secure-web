#!/bin/bash
set -e
DEST="$HOME/backups"
FILE="$DEST/webserver-$(date +%F-%H%M).tar.gz"
KEEP_DAYS=7

mkdir -p "$DEST"
sudo tar -czf "$FILE" /etc/nginx/sites-available /var/www/html 2>/dev/null
echo "$(date) backup ok: $FILE" >> "$HOME/backup.log"
logger -t webbackup "Backup done: $FILE"

# 7 din se purane backups hatao
find "$DEST" -name "webserver-*.tar.gz" -mtime +$KEEP_DAYS -delete
sudo chown "$USER":"$USER" "$FILE"
