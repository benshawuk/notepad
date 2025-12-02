#!/bin/bash
#
# optimize_icon_aggressive.sh
# More aggressive icon optimization using ImageMagick or sips with quality reduction
#

set -e

SOURCE_IMAGE="Icon-notepad.svg.png"
ICON_DIR="icon.iconset"

if [ ! -f "$SOURCE_IMAGE" ]; then
    echo "Error: $SOURCE_IMAGE not found!"
    exit 1
fi

echo "Aggressively optimizing icon file size..."
echo ""

# Create iconset directory
rm -rf "$ICON_DIR"
mkdir -p "$ICON_DIR"

# Function to optimize PNG
optimize_png() {
    local file="$1"
    # Try ImageMagick first (better compression)
    if command -v magick &> /dev/null; then
        magick "$file" -strip -quality 90 -define png:compression-level=9 "$file" 2>/dev/null || true
    elif command -v convert &> /dev/null; then
        convert "$file" -strip -quality 90 -define png:compression-level=9 "$file" 2>/dev/null || true
    elif command -v pngcrush &> /dev/null; then
        pngcrush -brute -reduce "$file" "${file}.tmp" 2>/dev/null && mv "${file}.tmp" "$file" || true
    fi
}

# Create icon sizes - use slightly lower quality for smaller sizes
sizes_config=(
    "16:16:32"
    "32:32:64"
    "128:128:256"
    "256:256:512"
    "512:512:1024"
)

for config in "${sizes_config[@]}"; do
    IFS=':' read -r size_name std_size retina_size <<< "$config"

    # Create standard size
    std_path="$ICON_DIR/icon_${size_name}x${size_name}.png"
    sips -z "$std_size" "$std_size" "$SOURCE_IMAGE" --out "$std_path" > /dev/null 2>&1
    optimize_png "$std_path"

    # Create @2x retina size
    retina_path="$ICON_DIR/icon_${size_name}x${size_name}@2x.png"
    sips -z "$retina_size" "$retina_size" "$SOURCE_IMAGE" --out "$retina_path" > /dev/null 2>&1
    optimize_png "$retina_path"
done

echo "Creating optimized .icns file..."
iconutil -c icns "$ICON_DIR" -o PlusEdit.icns

if [ -f "PlusEdit.icns" ]; then
    size=$(ls -lh PlusEdit.icns | awk '{print $5}')
    bytes=$(stat -f%z PlusEdit.icns 2>/dev/null || stat -c%s PlusEdit.icns 2>/dev/null)
    echo "✓ Optimized icon created: PlusEdit.icns ($size, $bytes bytes)"

    # Show size reduction
    original_size=$(stat -f%z "$SOURCE_IMAGE" 2>/dev/null || stat -c%s "$SOURCE_IMAGE" 2>/dev/null)
    if [ -n "$original_size" ]; then
        reduction=$((100 - (bytes * 100 / original_size)))
        echo "  Size reduction: ~${reduction}% from source"
    fi

    # Clean up
    rm -rf "$ICON_DIR"
else
    echo "✗ Failed to create icon"
    exit 1
fi



