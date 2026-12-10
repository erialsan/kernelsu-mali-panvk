#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/boot.log"
TIMEOUT=120
INTERVAL=3
ELAPSED=0

echo "=== service.sh started (timeout=${TIMEOUT}s) ===" >> "$LOG" 2>&1

while [ "$ELAPSED" -lt "$TIMEOUT" ]; do
  if [ "$(getprop sys.boot_completed)" = "1" ]; then
    echo "Boot completed at ~${ELAPSED}s" >> "$LOG" 2>&1
    exit 0
  fi
  sleep "$INTERVAL"
  ELAPSED=$((ELAPSED + INTERVAL))
done

if [ "$(getprop sys.boot_completed)" != "1" ]; then
  echo "FAILSAFE TRIGGERED at ${TIMEOUT}s: disabling module and rebooting" >> "$LOG" 2>&1
  touch "$MODDIR/disable"
  sync
  reboot
fi
