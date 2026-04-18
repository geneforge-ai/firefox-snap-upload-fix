#!/bin/bash
# Firefox Snap Upload Diagnostic
# Detects snap confinement issues and suggests fixes

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "  Firefox Snap Upload Diagnostic Tool"
echo "=========================================="
echo ""

# Check if Firefox is installed via Snap
if snap list firefox &>/dev/null; then
    echo -e "${GREEN}[OK]${NC} Firefox is installed via Snap"
    SNAP_VERSION=$(snap list firefox | awk 'NR==2 {print $2}')
    echo "   Version: $SNAP_VERSION"
else
    echo -e "${YELLOW}[INFO]${NC} Firefox is NOT installed via Snap"
    echo "   If you have upload issues, the cause is likely different."
    exit 0
fi

echo ""

# Check snap connections
HOME_CONNECTED=$(snap connections firefox | grep -c ":home" || true)
REMOVABLE_CONNECTED=$(snap connections firefox | grep -c ":removable-media" || true)

if [ "$HOME_CONNECTED" -gt 0 ]; then
    echo -e "${GREEN}[OK]${NC} Firefox Snap has 'home' interface connected"
else
    echo -e "${RED}[WARN]${NC} Firefox Snap is MISSING 'home' interface"
    echo "   Run: sudo snap connect firefox:home"
fi

if [ "$REMOVABLE_CONNECTED" -gt 0 ]; then
    echo -e "${GREEN}[OK]${NC} Firefox Snap has 'removable-media' interface connected"
else
    echo -e "${YELLOW}[INFO]${NC} Firefox Snap does NOT have 'removable-media' interface"
    echo "   Run: sudo snap connect firefox:removable-media  (only needed for USB/external files)"
fi

echo ""

# Check xdg-desktop-portal
if systemctl is-active --quiet xdg-desktop-portal 2>/dev/null; then
    echo -e "${GREEN}[OK]${NC} xdg-desktop-portal is running"
else
    echo -e "${RED}[WARN]${NC} xdg-desktop-portal is NOT running"
    echo "   File picker may fail silently without this service."
    echo "   Run: sudo apt install xdg-desktop-portal xdg-desktop-portal-gtk"
    echo "   Then: systemctl --user start xdg-desktop-portal"
fi

echo ""

# Check if file is in a safe location
if [ -n "$1" ]; then
    FILE_DIR=$(dirname "$1")
    echo "Checking file location: $FILE_DIR"
    case "$FILE_DIR" in
        "$HOME/Downloads"|"$HOME/Desktop"|"$HOME/Documents")
            echo -e "${GREEN}[OK]${NC} File is in a Snap-safe directory"
            ;;
        *)
            echo -e "${YELLOW}[INFO]${NC} File is outside Snap-safe directories"
            echo "   Snap-safe dirs: ~/Downloads, ~/Desktop, ~/Documents"
            echo "   Fix: cp \"$1\" ~/Downloads/"
            ;;
    esac
else
    echo -e "${YELLOW}[TIP]${NC} Pass a file path to check if it's in a Snap-safe dir:"
    echo "   ./firefox-snap-check.sh /path/to/file.pdf"
fi

echo ""
echo "=========================================="
echo "  Recommended Fix Order:"
echo "  1. Move file to ~/Downloads/ (fastest)"
echo "  2. Run: sudo snap connect firefox:home"
echo "  3. Run: sudo snap connect firefox:removable-media"
echo "  4. Ensure xdg-desktop-portal is installed and running"
echo "  5. If all else fails: use Chrome/Chromium or switch to .deb Firefox"
echo "=========================================="
