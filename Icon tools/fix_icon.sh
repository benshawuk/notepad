#!/bin/bash
#
# fix_icon.sh
# Creates a properly structured icon file for PlusEdit
#

set -e

echo "Creating properly structured icon..."

# Clean up any existing iconset
rm -rf icon.iconset
mkdir -p icon.iconset

# Create base icon image (Python script will create icon_base_1024.png)
echo "Creating base icon image..."
python3 create_icon_keep_base.py 2>&1 | grep -v "error:" || true

# Wait a moment for file to be written
sleep 1

BASE_IMAGE="icon_base_1024.png"

if [ ! -f "$BASE_IMAGE" ]; then
    echo "Base image not found, trying alternative method..."
    python3 create_notepad_icon.py 2>&1 | grep -v "error:" || true
    sleep 1
fi

if [ ! -f "$BASE_IMAGE" ]; then
    echo "Error: Could not create base image"
    exit 1
fi

echo "✓ Using base image: $BASE_IMAGE"

echo "Creating all required icon sizes from base image..."

# Create all required sizes - macOS requires specific naming
# Standard sizes
sips -z 16 16 "$BASE_IMAGE" --out "icon.iconset/icon_16x16.png" > /dev/null 2>&1
sips -z 32 32 "$BASE_IMAGE" --out "icon.iconset/icon_16x16@2x.png" > /dev/null 2>&1
sips -z 32 32 "$BASE_IMAGE" --out "icon.iconset/icon_32x32.png" > /dev/null 2>&1
sips -z 64 64 "$BASE_IMAGE" --out "icon.iconset/icon_32x32@2x.png" > /dev/null 2>&1
sips -z 128 128 "$BASE_IMAGE" --out "icon.iconset/icon_128x128.png" > /dev/null 2>&1
sips -z 256 256 "$BASE_IMAGE" --out "icon.iconset/icon_128x128@2x.png" > /dev/null 2>&1
sips -z 256 256 "$BASE_IMAGE" --out "icon.iconset/icon_256x256.png" > /dev/null 2>&1
sips -z 512 512 "$BASE_IMAGE" --out "icon.iconset/icon_256x256@2x.png" > /dev/null 2>&1
sips -z 512 512 "$BASE_IMAGE" --out "icon.iconset/icon_512x512.png" > /dev/null 2>&1
# 512x512@2x should be 1024x1024
sips -z 1024 1024 "$BASE_IMAGE" --out "icon.iconset/icon_512x512@2x.png" > /dev/null 2>&1

echo "Verifying iconset structure..."
ls -lh icon.iconset/

echo ""
echo "Creating .icns file..."
iconutil -c icns icon.iconset -o PlusEdit.icns

if [ $? -eq 0 ] && [ -f "PlusEdit.icns" ]; then
    echo "✓ Icon created successfully: PlusEdit.icns"
    echo "  Size: $(ls -lh PlusEdit.icns | awk '{print $5}')"

    # Verify the icon file
    file PlusEdit.icns

    # Clean up
    rm -rf icon.iconset
    if [ -f "icon_base_1024.png" ]; then
        rm icon_base_1024.png
    fi

    echo ""
    echo "✓ Icon is ready! Rebuild the app to use it:"
    echo "  ./rebuild_with_icon.sh"
else
    echo "✗ Error creating icon file"
    exit 1
fi

