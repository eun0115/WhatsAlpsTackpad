#!/usr/bin/env bash
# Standalone manifest-driven rollback for Dell Inspiron 13z 5323 Alps Touchpad
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib-dell5323-installer.sh
source "$ROOT_DIR/scripts/lib-dell5323-installer.sh"

QUIRK_DST="/etc/libinput/local-overrides.quirks"
XORG_DST="/etc/X11/xorg.conf.d/99-dell5323-touchpad.conf"
MARKER_BEGIN="# >>> DELL-5323-ALPS-BEGIN >>>"
MARKER_END="# <<< DELL-5323-ALPS-END <<<"

dell5323_require_root

if [ -f "$DELL5323_STATE_DIR/manifest.json" ]; then
    dell5323_rollback_component "touchpad"
fi

# Legacy safety cleanup
if [ -f "$QUIRK_DST" ] && grep -qF "$MARKER_BEGIN" "$QUIRK_DST"; then
    awk -v b="$MARKER_BEGIN" -v e="$MARKER_END" '
        $0 == b { skip=1; next }
        $0 == e { skip=0; next }
        !skip { print }
    ' "$QUIRK_DST" > "${QUIRK_DST}.tmp"
    if [ ! -s "${QUIRK_DST}.tmp" ] || ! grep -q '[^[:space:]]' "${QUIRK_DST}.tmp"; then
        rm -f "$QUIRK_DST" "${QUIRK_DST}.tmp"
        echo "[OK] Removed $QUIRK_DST"
    else
        mv "${QUIRK_DST}.tmp" "$QUIRK_DST"
        chmod 0644 "$QUIRK_DST"
        echo "[OK] Stripped Dell 5323 block from $QUIRK_DST"
    fi
fi

if [ -f "$XORG_DST" ] && grep -q "Dell Inspiron 13z 5323" "$XORG_DST" 2>/dev/null; then
    rm -f "$XORG_DST"
    echo "[OK] Removed $XORG_DST"
fi

echo "Rollback complete. Log out and back in to restore default libinput behavior."
