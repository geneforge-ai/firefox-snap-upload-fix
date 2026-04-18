#!/bin/bash
# Firefox Snap Upload Fix
# Attempts to automatically resolve common snap upload issues

set -e

echo "=========================================="
echo "  Firefox Snap Upload Fix"
echo "=========================================="
echo ""

if ! snap list firefox &>/dev/null; then
    echo "[SKIP] Firefox is not installed via Snap. Nothing to fix."
    exit 0
fi

echo "[1/4] Connecting Firefox Snap 'home' interface..."
sudo snap connect firefox:home 2>/dev/null || echo "    (already connected or failed)"

echo "[2/4] Connecting Firefox Snap 'removable-media' interface..."
sudo snap connect firefox:removable-media 2>/dev/null || echo "    (already connected or failed)"

echo "[3/4] Ensuring xdg-desktop-portal is installed..."
if ! dpkg -l xdg-desktop-portal &>/dev/null; then
    sudo apt-get update -qq
    sudo apt-get install -y -qq xdg-desktop-portal xdg-desktop-portal-gtk 2>/dev/null || \
        echo "    [WARN] Could not install portal packages. Install manually."
else
    echo "    [OK] xdg-desktop-portal is installed"
fi

echo "[4/4] Restarting Firefox..."
killall firefox 2>/dev/null || true
sleep 1

echo ""
echo "=========================================="
echo "  Done!"
echo ""
echo "  Next steps:"
echo "  1. Re-open Firefox"
echo "  2. If uploading a file, ensure it's in:"
echo "     ~/Downloads, ~/Desktop, or ~/Documents"
echo "  3. If the upload still fails, use Chrome/Chromium"
echo "     as a temporary workaround."
echo "=========================================="
