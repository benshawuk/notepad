#!/bin/bash
#
# fix_app_icon.sh
# Fixes icon display issues for PlusEdit
#

set -e

APP_PATH="build/PlusEdit.app"

if [ ! -d "$APP_PATH" ]; then
    echo "Error: App not found at $APP_PATH"
    echo "Build the app first: ./rebuild_with_icon.sh"
    exit 1
fi

echo "Fixing icon for PlusEdit..."
echo ""

# 1. Remove quarantine attribute
echo "1. Removing quarantine attribute..."
xattr -d com.apple.quarantine "$APP_PATH" 2>/dev/null || echo "   (no quarantine attribute)"

# 2. Update timestamps
echo "2. Updating timestamps..."
touch "$APP_PATH"
touch "$APP_PATH/Contents/Resources/PlusEdit.icns"

# 3. Register with Launch Services
echo "3. Registering with Launch Services..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP_PATH" 2>/dev/null || true

# 4. Clear icon cache
echo "4. Clearing icon cache..."
killall Finder 2>/dev/null || true
sleep 1

# 5. Clear caches
rm -rf ~/Library/Caches/com.apple.dock.iconcache 2>/dev/null || true
find /private/var/folders/ -name com.apple.dock.iconcache -exec rm {} \; 2>/dev/null || true

echo ""
echo "✓ Icon fix complete!"
echo ""
echo "The app should now display the correct icon."
echo "If you still see issues:"
echo "  1. Quit PlusEdit completely"
echo "  2. Log out and log back in (or restart)"
echo "  3. Open: open build/PlusEdit.app"



