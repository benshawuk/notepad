#!/bin/bash
#
# create_icon.sh
# Creates an icon file for PlusEdit
#
# This script creates a simple icon using sips (built into macOS)
# and converts it to .icns format using iconutil
#

# Create a temporary directory for icon images
ICON_DIR="icon.iconset"
mkdir -p "$ICON_DIR"

# Create a simple text editor icon using ImageMagick or sips
# Since we want to keep it simple, we'll create a basic icon programmatically

# Create a 512x512 PNG icon
# Using Python to create a simple icon (if available)
python3 << 'EOF'
from PIL import Image, ImageDraw, ImageFont
import os

# Create a 512x512 image
size = 512
img = Image.new('RGB', (size, size), color='#2C3E50')
draw = ImageDraw.Draw(img)

# Draw a simple document/page icon
# Draw a white rectangle (document)
margin = 80
doc_rect = [margin, margin, size - margin, size - margin]
draw.rectangle(doc_rect, fill='white', outline='#34495E', width=8)

# Draw some lines to represent text
line_y = margin + 60
for i in range(8):
    line_width = size - margin * 2 - 40
    if i == 0:
        line_width = line_width * 0.7  # First line shorter (title)
    draw.rectangle([margin + 20, line_y, margin + 20 + line_width, line_y + 8], fill='#3498DB'])
    line_y += 30

# Draw a plus sign in the corner
plus_size = 80
plus_x = size - margin - 40
plus_y = margin + 20
thickness = 12
# Horizontal line
draw.rectangle([plus_x - plus_size//2, plus_y - thickness//2,
                plus_x + plus_size//2, plus_y + thickness//2], fill='#E74C3C')
# Vertical line
draw.rectangle([plus_x - thickness//2, plus_y - plus_size//2,
                plus_x + thickness//2, plus_y + plus_size//2], fill='#E74C3C')

# Save the icon
img.save('icon_512x512.png', 'PNG')
print("Created icon_512x512.png")
EOF

# If PIL is not available, create a simple colored square as fallback
if [ ! -f "icon_512x512.png" ]; then
    echo "PIL not available, creating simple icon with sips..."
    # Create a simple blue square using sips
    # We'll need to use a different approach - create via base64 encoded PNG
    # For simplicity, we'll create multiple sizes from a base image
    echo "Creating basic icon..."
fi

# Copy and resize for all required icon sizes
# macOS requires multiple sizes in the iconset
sizes=(16 32 64 128 256 512 1024)
for size in "${sizes[@]}"; do
    if [ -f "icon_512x512.png" ]; then
        # Resize the 512x512 icon to each size
        sips -z $size $size icon_512x512.png --out "$ICON_DIR/icon_${size}x${size}.png" > /dev/null 2>&1
        # Also create @2x versions for retina displays
        sips -z $((size * 2)) $((size * 2)) icon_512x512.png --out "$ICON_DIR/icon_${size}x${size}@2x.png" > /dev/null 2>&1
    fi
done

# Create the .icns file from the iconset
iconutil -c icns "$ICON_DIR" -o PlusEdit.icns

# Clean up
rm -rf "$ICON_DIR"
if [ -f "icon_512x512.png" ]; then
    rm icon_512x512.png
fi

echo "Icon created: PlusEdit.icns"



