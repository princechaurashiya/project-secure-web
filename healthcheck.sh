#!/bin/bash
LOG="$HOME/healthcheck.log"
DISK_LIMIT=80
status="OK"

# 1. nginx chal raha hai?
if ! systemctl is-active --quiet nginx; then
  echo "$(date) ALERT: nginx down" >> "$LOG"
  status="FAIL"
fi

# 2. HTTPS jawab de raha hai?
code=$(curl -sk -o /dev/null -w "%{http_code}" https://localhost)
if [ "$code" != "200" ]; then
  echo "$(date) ALERT: HTTPS returned $code" >> "$LOG"
  status="FAIL"
fi

# 3. Disk
disk=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
if [ "$disk" -gt "$DISK_LIMIT" ]; then
  echo "$(date) ALERT: disk $disk%" >> "$LOG"
  status="FAIL"
fi

echo "$(date) status=$status https=$code disk=$disk%" >> "$LOG"
[ "$status" = "OK" ]
