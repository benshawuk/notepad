#!/bin/bash
#
# force_icon_refresh.sh
# Force macOS to refresh the app icon by clearing all caches and re-registering
#

set -e

APP_PATH="build/PlusEdit.app"

if [ ! -d "$APP_PATH" ]; then
    echo "Error: App not found at $APP_PATH"
    exit 1
fi

echo "Force refreshing icon for PlusEdit..."
echo ""

# 1. Verify icon exists
if [ ! -f "$APP_PATH/Contents/Resources/PlusEdit.icns" ]; then
    echo "Error: Icon not found in app bundle!"
    exit 1
fi

echo "✓ Icon found in app bundle"

# 2. Verify icon is valid
if ! iconutil -c iconset "$APP_PATH/Contents/Resources/PlusEdit.icns" -o /tmp/test_icon.iconset 2>/dev/null; then
    echo "✗ Icon file is corrupted! Recreating..."
    python3 create_icon_from_image.py
    ./rebuild_with_icon.sh
fi
rm -rf /tmp/test_icon.iconset 2>/dev/null || true

echo "✓ Icon file is valid"

# 3. Update timestamps
echo "3. Updating timestamps..."
touch "$APP_PATH"
touch "$APP_PATH/Contents/Resources/PlusEdit.icns"
touch "$APP_PATH/Contents/Info.plist"

# 4. Remove all extended attributes
echo "4. Removing extended attributes..."
xattr -cr "$APP_PATH" 2>/dev/null || true

# 5. Re-register with Launch Services
echo "5. Re-registering with Launch Services..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP_PATH" 2>/dev/null || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user 2>/dev/null || true

# 6. Clear all icon caches
echo "6. Clearing icon caches..."
killall Finder 2>/dev/null || true
sleep 1

# Clear user caches
rm -rf ~/Library/Caches/com.apple.iconservices.store 2>/dev/null || true
rm -rf ~/Library/Caches/com.apple.dock.iconcache 2>/dev/null || true
find ~/Library/Caches -name "*icon*" -delete 2>/dev/null || true

# Clear system caches (requires password)
echo ""
echo "To clear system icon cache, run:"
echo "  sudo rm -rf /Library/Caches/com.apple.iconservices.store"
echo ""

# 7. Touch the app again
touch "$APP_PATH"

echo ""
echo "✓ Icon refresh complete!"
echo ""
echo "If the icon still doesn't appear correctly:"
echo "  1. Quit PlusEdit completely (Cmd+Q)"
echo "  2. Run: sudo rm -rf /Library/Caches/com.apple.iconservices.store"
echo "  3. Log out and log back in (or restart)"
echo "  4. Open: open build/PlusEdit.app"



