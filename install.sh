#!/usr/bin/env bash
##
# edward-alchemist installer
# A tiny hand-pixelled Edward Elric who lives on your desktop and
# transmutes your wallpaper (+ full Material You re-theme on Caelestia).
#
# Usage:
#   ./install.sh             install + autostart + launch
#   ./install.sh --uninstall remove everything
##

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'

CONF_DIR="$HOME/.config/quickshell/alchemist"
CAELESTIA_USER_CONF="$HOME/.config/caelestia/hypr-user.conf"
AUTOSTART_LINE="exec-once = qs -c alchemist -d"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

uninstall() {
    echo -e "${YELLOW}Uninstalling edward-alchemist...${NC}"
    pkill -f 'qs -c alchemist' 2>/dev/null || true
    rm -rf "$CONF_DIR"
    if [[ -f "$CAELESTIA_USER_CONF" ]]; then
        sed -i "\|qs -c alchemist|d; \|Alchemist widget|d" "$CAELESTIA_USER_CONF"
    fi
    echo -e "${GREEN}✓ Removed. Equivalent exchange complete.${NC}"
    exit 0
}

[[ "${1:-}" == "--uninstall" ]] && uninstall

echo -e "${YELLOW}Installing edward-alchemist...${NC}"

# ---- dependency checks ----
if ! command -v qs >/dev/null; then
    echo -e "${RED}✗ quickshell (qs) not found.${NC}"
    echo "  Install it first:  paru -S quickshell-git   (or quickshell)"
    exit 1
fi

if ! command -v caelestia >/dev/null; then
    echo -e "${YELLOW}! caelestia CLI not found.${NC}"
    echo "  Ed's click runs 'caelestia wallpaper -r' by default."
    echo "  No Caelestia? Edit the Process command in shell.qml to any command"
    echo "  you like, e.g. [\"swww\", \"img\", \"...\"] or a script of your own."
fi

# ---- install files ----
mkdir -p "$CONF_DIR"
cp "$SCRIPT_DIR/shell.qml" "$SCRIPT_DIR/PixelSprite.qml" "$CONF_DIR/"
echo -e "${GREEN}✓ Installed to $CONF_DIR${NC}"

# ---- autostart ----
if [[ -d "$(dirname "$CAELESTIA_USER_CONF")" ]]; then
    touch "$CAELESTIA_USER_CONF"
    if ! grep -qF "$AUTOSTART_LINE" "$CAELESTIA_USER_CONF"; then
        {
            echo ""
            echo "# Alchemist widget — Edward Elric wallpaper transmutation"
            echo "$AUTOSTART_LINE"
        } >> "$CAELESTIA_USER_CONF"
        echo -e "${GREEN}✓ Autostart added to $CAELESTIA_USER_CONF${NC}"
    else
        echo -e "${GREEN}✓ Autostart already present${NC}"
    fi
else
    echo -e "${YELLOW}! No Caelestia config dir. Add this to your hyprland config yourself:${NC}"
    echo "    $AUTOSTART_LINE"
fi

# ---- launch now ----
pkill -f 'qs -c alchemist' 2>/dev/null || true
sleep 0.5
qs -c alchemist -d >/dev/null 2>&1 || setsid qs -c alchemist >/dev/null 2>&1 &

echo ""
echo -e "${GREEN}✓ Done. Ed is at the bottom-right of your desktop.${NC}"
echo "  He sits BEHIND windows (desktop-pet style) — visit an empty"
echo "  workspace and click him to transmute your wallpaper."
echo ""
echo "  Tip: he picks randomly from ~/Pictures/Wallpapers — feed it well."
