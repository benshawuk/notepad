#!/bin/bash
#
# fix_icon_permanent.sh
# Permanently fixes the icon issue by ensuring it's properly included and cached
#

set -e

echo "=== Permanent Icon Fix for PlusEdit ==="
echo ""

# Step 1: Recreate icon from source
if [ ! -f "Icon-notepad.svg.png" ]; then
    echo "Error: Icon-notepad.svg.png not found!"
    exit 1
fi

echo "1. Recreating icon from source..."
python3 create_icon_from_image.py 2>&1 | tail -3

# Step 2: Rebuild app to ensure icon is included
echo ""
echo "2. Rebuilding app with icon..."
./rebuild_with_icon.sh 2>&1 | tail -5

# Step 3: Verify icon is in bundle
echo ""
echo "3. Verifying icon in app bundle..."
if [ -f "build/PlusEdit.app/Contents/Resources/PlusEdit.icns" ]; then
    ICON_SIZE=$(ls -lh build/PlusEdit.app/Contents/Resources/PlusEdit.icns | awk '{print $5}')
    echo "   ✓ Icon found: $ICON_SIZE"
else
    echo "   ✗ Icon NOT found in bundle!"
    echo "   Manually copying..."
    mkdir -p build/PlusEdit.app/Contents/Resources
    cp PlusEdit.icns build/PlusEdit.app/Contents/Resources/
    echo "   ✓ Icon copied"
fi

# Step 4: Remove all extended attributes
echo ""
echo "4. Removing extended attributes..."
xattr -cr build/PlusEdit.app 2>/dev/null || true

# Step 5: Update timestamps
echo "5. Updating timestamps..."
touch build/PlusEdit.app
touch build/PlusEdit.app/Contents/Resources/PlusEdit.icns
touch build/PlusEdit.app/Contents/Info.plist

# Step 6: Re-register with Launch Services
echo "6. Re-registering with Launch Services..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f build/PlusEdit.app 2>/dev/null || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -kill -r -domain local -domain system -domain user 2>/dev/null || true

# Step 7: Clear ALL icon caches
echo "7. Clearing icon caches..."
killall Finder 2>/dev/null || true
sleep 1

# Clear user caches
rm -rf ~/Library/Caches/com.apple.iconservices.store 2>/dev/null || true
rm -rf ~/Library/Caches/com.apple.dock.iconcache 2>/dev/null || true
find ~/Library/Caches -name "*icon*" -delete 2>/dev/null || true

# Clear system caches (requires password)
echo ""
echo "=== IMPORTANT: Clear System Cache ==="
echo "Run this command (requires your password):"
echo "  sudo rm -rf /Library/Caches/com.apple.iconservices.store"
echo ""

# Step 8: Touch app again
touch build/PlusEdit.app

echo "=== Fix Complete ==="
echo ""
echo "Next steps:"
echo "1. Run: sudo rm -rf /Library/Caches/com.apple.iconservices.store"
echo "2. Log out and log back in (or restart)"
echo "3. Open: open build/PlusEdit.app"
echo ""
echo "The icon should now persist!"



