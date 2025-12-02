#!/bin/bash
#
# create_icon_simple.sh
# Creates a simple icon file for PlusEdit using only built-in macOS tools
#
# This is a fallback if PIL/Pillow is not available
#

# Create a temporary directory for icon images
ICON_DIR="icon.iconset"
mkdir -p "$ICON_DIR"

# Create a 1024x1024 base image (largest size, we'll resize from this)
# Using a blue color that represents a text editor
sips --newColor "#3498DB" --pixelsW 1024 --pixelsH 1024 --out "$ICON_DIR/base.png" > /dev/null 2>&1

# iconutil requires specific filenames. Create all required sizes:
# icon_16x16.png, icon_16x16@2x.png, icon_32x32.png, etc.

# 16x16
sips -z 16 16 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_16x16.png" > /dev/null 2>&1
sips -z 32 32 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_16x16@2x.png" > /dev/null 2>&1

# 32x32
sips -z 32 32 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_32x32.png" > /dev/null 2>&1
sips -z 64 64 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_32x32@2x.png" > /dev/null 2>&1

# 128x128
sips -z 128 128 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_128x128.png" > /dev/null 2>&1
sips -z 256 256 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_128x128@2x.png" > /dev/null 2>&1

# 256x256
sips -z 256 256 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_256x256.png" > /dev/null 2>&1
sips -z 512 512 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_256x256@2x.png" > /dev/null 2>&1

# 512x512
sips -z 512 512 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_512x512.png" > /dev/null 2>&1
sips -z 1024 1024 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_512x512@2x.png" > /dev/null 2>&1

# Create the .icns file from the iconset
iconutil -c icns "$ICON_DIR" -o PlusEdit.icns

# Clean up
rm -rf "$ICON_DIR"

if [ -f "PlusEdit.icns" ]; then
    echo "Icon created successfully: PlusEdit.icns"
else
    echo "Warning: Icon creation may have failed. The app will still build without a custom icon."
fi

