#!/bin/bash
#
# clear_icon_cache.sh
# Clears macOS icon cache so new icons are displayed
#

echo "Clearing macOS icon cache..."
echo ""

# Kill Finder to release icon cache
echo "1. Restarting Finder..."
killall Finder 2>/dev/null || true
sleep 1

# Clear system icon cache
echo "2. Clearing system icon cache..."
sudo rm -rf /Library/Caches/com.apple.iconservices.store 2>/dev/null || echo "   (requires sudo - run manually if needed)"

# Clear user icon cache
echo "3. Clearing user icon cache..."
find /private/var/folders/ -name com.apple.dock.iconcache -exec rm {} \; 2>/dev/null || true

# Clear Dock cache
echo "4. Clearing Dock cache..."
rm -rf ~/Library/Caches/com.apple.dock.iconcache 2>/dev/null || true

echo ""
echo "✓ Icon cache cleared!"
echo ""
echo "Finder will restart automatically. The new icon should appear."
echo "If not, try:"
echo "  - Quit and reopen PlusEdit"
echo "  - Log out and log back in"
echo "  - Restart your Mac"



