#!/system/bin/sh
MODDIR=${0%/*}
LOG="$MODDIR/boot.log"
HW_DIR="$MODDIR/system/vendor/lib64/hw"
MT_DIR="$HW_DIR/mt6789"
TARGET="$MT_DIR/vulkan.mali.so"

{
  echo "=== post-fs-data $(date 2>/dev/null) ==="
  if [ ! -f "$TARGET" ]; then
    echo "ERROR: missing $TARGET"
    exit 0
  fi
  chown 0:2000 "$HW_DIR" "$MT_DIR"
  chmod 0755 "$HW_DIR" "$MT_DIR"
  chcon u:object_r:vendor_hal_file:s0 "$HW_DIR"
  chcon u:object_r:vendor_file:s0 "$MT_DIR"

  chown 0:0 "$TARGET"
  chmod 0644 "$TARGET"
  chcon u:object_r:same_process_hal_file:s0 "$TARGET"
  ls -laZ "$TARGET"
} > "$LOG" 2>&1
