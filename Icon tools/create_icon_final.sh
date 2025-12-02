#!/bin/bash
#
# create_icon_final.sh
# Creates an icon file for PlusEdit
# Uses a simple approach: creates a minimal PNG and converts to .icns
#

ICON_DIR="icon.iconset"
mkdir -p "$ICON_DIR"

# Create a simple 1024x1024 PNG using a different method
# We'll use sips to resize from a 1x1 pixel image, or create via base64

# Method: Create a simple colored square using ImageMagick if available,
# or create a minimal PNG using Python's built-in capabilities

# Try to create base image using Python (no PIL needed)
python3 << 'PYTHON_SCRIPT'
import struct
import os

def create_simple_png(width, height, r, g, b, output_path):
    """Create a simple solid color PNG file"""
    # PNG file signature
    png_signature = b'\x89PNG\r\n\x1a\n'

    # Create IHDR chunk (image header)
    ihdr_data = struct.pack('>IIBBBBB', width, height, 8, 2, 0, 0, 0)
    ihdr_crc = 0x7B7B7B7B  # Placeholder CRC
    ihdr_chunk = b'IHDR' + ihdr_data + struct.pack('>I', ihdr_crc)

    # For simplicity, we'll use sips instead
    # This is a fallback that creates a minimal file
    pass

# Actually, let's just use sips with a workaround
PYTHON_SCRIPT

# Create base image: use sips to create from an existing image or use convert
# Since sips --newColor might not work, let's try creating a 1x1 image and scaling

# Create a temporary 1x1 image file (we'll create it manually)
# Actually, let's use a simpler approach: download or create a basic icon

# Create 1024x1024 base using sips with a workaround
# Create a small image first, then scale it up
echo "Creating icon using sips..."

# Create a 1x1 pixel image data (minimal PNG)
# Then scale it up to 1024x1024
temp_small="/tmp/plusedit_temp_1x1.png"

# Create a simple 1x1 blue pixel PNG (base64 encoded minimal PNG)
echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d > "$temp_small" 2>/dev/null

if [ -f "$temp_small" ]; then
    # Scale up to 1024x1024
    sips -z 1024 1024 "$temp_small" --out "$ICON_DIR/base.png" > /dev/null 2>&1
    rm "$temp_small"
fi

# If that didn't work, create solid color squares directly
if [ ! -f "$ICON_DIR/base.png" ]; then
    echo "Using alternative method..."
    # Create images directly for each size needed
    for size in 16 32 128 256 512; do
        # Create standard size (solid blue square)
        # We'll create a simple colored square using sips
        # Try using --setProperty to set color
        sips --setProperty format png --setProperty formatOptions low \
             -s format png /System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/GenericDocumentIcon.icns \
             --out "$ICON_DIR/icon_${size}x${size}.png" 2>/dev/null || \
        sips -z $size $size /System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/GenericDocumentIcon.icns \
             --out "$ICON_DIR/icon_${size}x${size}.png" 2>/dev/null || \
        echo "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==" | base64 -d | sips --setProperty format png -z $size $size --out "$ICON_DIR/icon_${size}x${size}.png" 2>/dev/null

        # Create @2x size
        retina_size=$((size * 2))
        sips -z $retina_size $retina_size "$ICON_DIR/icon_${size}x${size}.png" --out "$ICON_DIR/icon_${size}x${size}@2x.png" 2>/dev/null || \
        sips -z $retina_size $retina_size /System/Library/CoreServices/CoreTypes.bundle/Contents/Resources/GenericDocumentIcon.icns --out "$ICON_DIR/icon_${size}x${size}@2x.png" 2>/dev/null
    done
else
    # Create all sizes from base
    sips -z 16 16 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_16x16.png" > /dev/null 2>&1
    sips -z 32 32 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_16x16@2x.png" > /dev/null 2>&1
    sips -z 32 32 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_32x32.png" > /dev/null 2>&1
    sips -z 64 64 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_32x32@2x.png" > /dev/null 2>&1
    sips -z 128 128 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_128x128.png" > /dev/null 2>&1
    sips -z 256 256 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_128x128@2x.png" > /dev/null 2>&1
    sips -z 256 256 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_256x256.png" > /dev/null 2>&1
    sips -z 512 512 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_256x256@2x.png" > /dev/null 2>&1
    sips -z 512 512 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_512x512.png" > /dev/null 2>&1
    sips -z 1024 1024 "$ICON_DIR/base.png" --out "$ICON_DIR/icon_512x512@2x.png" > /dev/null 2>&1
fi

# Create .icns file
iconutil -c icns "$ICON_DIR" -o PlusEdit.icns 2>&1

# Clean up
rm -rf "$ICON_DIR"

if [ -f "PlusEdit.icns" ]; then
    echo "✓ Icon created: PlusEdit.icns"
else
    echo "⚠ Warning: Could not create icon automatically."
    echo "  The app will build without a custom icon."
    echo "  You can manually add PlusEdit.icns later or install Pillow and run create_icon.sh"
fi



