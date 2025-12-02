#!/bin/bash
#
# optimize_icon.sh
# Optimizes the icon file size by compressing PNGs before creating .icns
#

set -e

SOURCE_IMAGE="Icon-notepad.svg.png"
ICON_DIR="icon.iconset"

if [ ! -f "$SOURCE_IMAGE" ]; then
    echo "Error: $SOURCE_IMAGE not found!"
    exit 1
fi

echo "Optimizing icon file size..."
echo ""

# Create iconset directory
rm -rf "$ICON_DIR"
mkdir -p "$ICON_DIR"

# Create optimized icon sizes
# Use sips with compression options to reduce file size
sizes_config=(
    "16:16:32"
    "32:32:64"
    "128:128:256"
    "256:256:512"
    "512:512:1024"
)

for config in "${sizes_config[@]}"; do
    IFS=':' read -r size_name std_size retina_size <<< "$config"

    # Create standard size with compression
    std_path="$ICON_DIR/icon_${size_name}x${size_name}.png"
    sips -z "$std_size" "$std_size" "$SOURCE_IMAGE" --out "$std_path" > /dev/null 2>&1
    # Optimize PNG compression
    if command -v pngquant &> /dev/null; then
        pngquant --quality=85-95 --ext .png --force "$std_path" 2>/dev/null || true
    fi
    echo "  ✓ Created $std_path"

    # Create @2x retina size with compression
    retina_path="$ICON_DIR/icon_${size_name}x${size_name}@2x.png"
    sips -z "$retina_size" "$retina_size" "$SOURCE_IMAGE" --out "$retina_path" > /dev/null 2>&1
    # Optimize PNG compression
    if command -v pngquant &> /dev/null; then
        pngquant --quality=85-95 --ext .png --force "$retina_path" 2>/dev/null || true
    fi
    echo "  ✓ Created $retina_path"
done

echo ""
echo "Creating optimized .icns file..."
iconutil -c icns "$ICON_DIR" -o PlusEdit.icns

if [ -f "PlusEdit.icns" ]; then
    size=$(ls -lh PlusEdit.icns | awk '{print $5}')
    bytes=$(stat -f%z PlusEdit.icns 2>/dev/null || stat -c%s PlusEdit.icns 2>/dev/null)
    echo "✓ Optimized icon created: PlusEdit.icns ($size, $bytes bytes)"

    # Clean up
    rm -rf "$ICON_DIR"
else
    echo "✗ Failed to create icon"
    exit 1
fi



