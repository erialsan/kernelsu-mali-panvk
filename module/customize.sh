SKIPUNZIP=0

[ "$ARCH" = "arm64" ] || abort "! arm64 required (got: $ARCH)"
[ "$API" -ge 31 ] || abort "! Android 12+ (API 31+) required (got: $API)"

TARGET_STOCK="/vendor/lib64/hw/mt6789/vulkan.mali.so"
[ -f "$TARGET_STOCK" ] || abort "! Stock driver not found: $TARGET_STOCK"

ui_print "- Target verified: $TARGET_STOCK"

set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
set_perm "$MODPATH/system/vendor/lib64/hw" 0 2000 0755 "u:object_r:vendor_hal_file:s0"
set_perm "$MODPATH/system/vendor/lib64/hw/mt6789" 0 2000 0755 "u:object_r:vendor_file:s0"
set_perm "$MODPATH/system/vendor/lib64/hw/mt6789/vulkan.mali.so" 0 0 0644 "u:object_r:same_process_hal_file:s0"

ui_print "- Failsafe: auto-disables and reboots if boot exceeds 120s"
ui_print "- Safe mode: press Volume Down 3+ times during boot"
