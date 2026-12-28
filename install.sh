#!/usr/bin/env bash
# Standalone cross-distro installer for Dell Inspiron 13z 5323 Alps Touchpad (ACPI\DLL055B)
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib-dell5323-installer.sh
source "$ROOT_DIR/scripts/lib-dell5323-installer.sh"

QUIRK_SRC="$ROOT_DIR/configs/local-overrides.quirks"
XORG_SRC="$ROOT_DIR/configs/99-dell5323-touchpad.conf"
QUIRK_DST="/etc/libinput/local-overrides.quirks"
XORG_DST="/etc/X11/xorg.conf.d/99-dell5323-touchpad.conf"
MARKER_BEGIN="# >>> DELL-5323-ALPS-BEGIN >>>"
MARKER_END="# <<< DELL-5323-ALPS-END <<<"

dell5323_require_root
dell5323_check_platform
dell5323_check_hardware
dell5323_check_deps "awk,install,python3" "gsettings,libinput"
dell5323_manifest init

# 1. Install DMI-scoped libinput local-overrides.quirks (works on Wayland & X11 across all distros)
dell5323_install_managed_block "touchpad" "$QUIRK_DST" "$MARKER_BEGIN" "$MARKER_END" "$QUIRK_SRC"
echo "[OK] Installed DMI-scoped libinput quirks -> $QUIRK_DST"

# 2. Install Xorg libinput fallback (ignored automatically under Wayland)
dell5323_install_file "touchpad" 0644 "$XORG_SRC" "$XORG_DST"
echo "[OK] Installed Xorg touchpad fallback -> $XORG_DST"

# 3. Apply desktop-environment touchpad defaults where supported (saving originals in manifest)
TARGET_USER="$(dell5323_detect_target_user)"
if [ -n "$TARGET_USER" ] && dell5323_user_bus_available "$TARGET_USER"; then
    if dell5323_gsettings_has_schema "$TARGET_USER" "org.gnome.desktop.peripherals.touchpad"; then
        echo "[INFO] Applying GNOME touchpad defaults for $TARGET_USER (originals saved in manifest)..."
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad tap-to-click true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad tap-and-drag true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad two-finger-scrolling-enabled true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad disable-while-typing true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad click-method "'areas'"
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.gnome.desktop.peripherals.touchpad speed 0.35
        echo "[OK] Verified GNOME tap-to-click: $(dell5323_run_as_user "$TARGET_USER" gsettings get org.gnome.desktop.peripherals.touchpad tap-to-click 2>/dev/null || echo unknown)"
    fi
    if dell5323_gsettings_has_schema "$TARGET_USER" "org.cinnamon.desktop.peripherals.touchpad"; then
        echo "[INFO] Applying Cinnamon touchpad defaults for $TARGET_USER..."
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.cinnamon.desktop.peripherals.touchpad tap-to-click true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.cinnamon.desktop.peripherals.touchpad two-finger-scrolling-enabled true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.cinnamon.desktop.peripherals.touchpad disable-while-typing true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.cinnamon.desktop.peripherals.touchpad speed 0.35
    fi
    if dell5323_gsettings_has_schema "$TARGET_USER" "org.mate.peripherals-touchpad"; then
        echo "[INFO] Applying MATE touchpad defaults for $TARGET_USER..."
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.mate.peripherals-touchpad tap-to-click true
        dell5323_set_gsetting "touchpad" "$TARGET_USER" org.mate.peripherals-touchpad disable-while-typing true
    fi
fi

dell5323_manifest mark-component "touchpad" "$(date -Is)"

echo ""
echo "Dell Inspiron 13z 5323 Alps Touchpad installation complete."
echo "  - Log out and back in for libinput quirks to take full effect."
echo "  - Verify   : sudo bash $ROOT_DIR/scripts/probe-alps.sh"
echo "  - Rollback : sudo bash $ROOT_DIR/uninstall.sh"
