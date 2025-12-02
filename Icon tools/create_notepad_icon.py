#!/usr/bin/env python3
#
# create_notepad_icon.py
# Creates a Notepad-like icon for PlusEdit
# This creates an icon that resembles the classic Windows Notepad icon
#

import os
import subprocess
import sys

def create_notepad_icon():
    """Create a notepad-style icon using Python PIL or fallback methods"""

    # Try to use PIL/Pillow first for better quality
    try:
        from PIL import Image, ImageDraw

        # Create a 1024x1024 image (high resolution for all icon sizes)
        size = 1024
        img = Image.new('RGB', (size, size), color='#F5F5DC')  # Beige/cream background
        draw = ImageDraw.Draw(img)

        # Draw the notepad/page shape with rounded corners
        margin = 60
        page_rect = [margin, margin, size - margin, size - margin]

        # Draw shadow first (slightly offset)
        shadow_offset = 8
        shadow_rect = [margin + shadow_offset, margin + shadow_offset,
                       size - margin + shadow_offset, size - margin + shadow_offset]
        draw.rounded_rectangle(shadow_rect, radius=20, fill='#CCCCCC', outline=None)

        # Draw main page (white/cream)
        draw.rounded_rectangle(page_rect, radius=20, fill='#FFFFFF', outline='#E0E0E0', width=4)

        # Draw spiral binding on the left side (like a notebook)
        binding_x = margin + 30
        binding_width = 25
        for i in range(8):
            y = margin + 50 + (i * 120)
            # Draw spiral holes
            draw.ellipse([binding_x - 8, y - 8, binding_x + 8, y + 8], fill='#F5F5DC', outline='#CCCCCC', width=2)

        # Draw horizontal lines (like ruled paper)
        line_start_x = margin + 80
        line_end_x = size - margin - 40
        line_y = margin + 100

        for i in range(12):
            # Draw a text line
            line_width = line_end_x - line_start_x
            if i == 0:
                # First line is shorter (like a title)
                line_width = int(line_width * 0.6)
            elif i % 3 == 0:
                # Every 3rd line is slightly shorter
                line_width = int(line_width * 0.85)

            # Draw line
            draw.rectangle([line_start_x, line_y, line_start_x + line_width, line_y + 3],
                          fill='#E8E8E8', outline=None)
            line_y += 65

        # Draw a plus sign in the top right corner (for "PlusEdit")
        plus_size = 100
        plus_x = size - margin - 80
        plus_y = margin + 60
        thickness = 16

        # Horizontal line of plus
        draw.rectangle([plus_x - plus_size//2, plus_y - thickness//2,
                       plus_x + plus_size//2, plus_y + thickness//2], fill='#4A90E2', outline=None)
        # Vertical line of plus
        draw.rectangle([plus_x - thickness//2, plus_y - plus_size//2,
                       plus_x + thickness//2, plus_y + plus_size//2], fill='#4A90E2', outline=None)

        # Save the base image
        base_path = "icon_base_1024.png"
        img.save(base_path, 'PNG')
        print(f"Created base icon: {base_path}")
        return base_path

    except ImportError:
        print("PIL/Pillow not available. Installing...")
        try:
            subprocess.check_call([sys.executable, "-m", "pip", "install", "Pillow", "--user", "--quiet"])
            # Retry after installation
            return create_notepad_icon()
        except:
            print("Could not install Pillow. Trying --break-system-packages...")
            try:
                subprocess.check_call([sys.executable, "-m", "pip", "install", "Pillow", "--break-system-packages", "--quiet"])
                return create_notepad_icon()
            except:
                print("Could not install Pillow. Using fallback method...")
                return None

def create_iconset_from_base(base_image_path):
    """Create all required icon sizes from the base image"""
    icon_dir = "icon.iconset"
    os.makedirs(icon_dir, exist_ok=True)

    if not base_image_path or not os.path.exists(base_image_path):
        print("Base image not found, creating simple colored icon...")
        # Fallback: create simple colored squares
        sizes = [16, 32, 128, 256, 512]
        for size in sizes:
            # Create standard size
            subprocess.run(['sips', '--newColor', '#4A90E2', '--pixelsW', str(size),
                          '--pixelsH', str(size), '--out',
                          f'{icon_dir}/icon_{size}x{size}.png'],
                         capture_output=True)
            # Create @2x size
            retina_size = size * 2
            subprocess.run(['sips', '--newColor', '#4A90E2', '--pixelsW', str(retina_size),
                          '--pixelsH', str(retina_size), '--out',
                          f'{icon_dir}/icon_{size}x{size}@2x.png'],
                         capture_output=True)
    else:
        # Create all required sizes from base image
        sizes_config = [
            (16, 16, 32),   # 16x16 and 16x16@2x (32x32)
            (32, 32, 64),   # 32x32 and 32x32@2x (64x64)
            (128, 128, 256), # 128x128 and 128x128@2x (256x256)
            (256, 256, 512), # 256x256 and 256x256@2x (512x512)
            (512, 512, 1024) # 512x512 and 512x512@2x (1024x1024)
        ]

        for size_name, std_size, retina_size in sizes_config:
            # Create standard size
            std_path = f'{icon_dir}/icon_{size_name}x{size_name}.png'
            subprocess.run(['sips', '-z', str(std_size), str(std_size),
                          base_image_path, '--out', std_path],
                         capture_output=True)

            # Create @2x retina size
            retina_path = f'{icon_dir}/icon_{size_name}x{size_name}@2x.png'
            subprocess.run(['sips', '-z', str(retina_size), str(retina_size),
                          base_image_path, '--out', retina_path],
                         capture_output=True)

    return icon_dir

def main():
    print("Creating Notepad-style icon for PlusEdit...")

    # Create the base icon image
    base_image = create_notepad_icon()

    # Create iconset from base
    icon_dir = create_iconset_from_base(base_image)

    # Create .icns file
    result = subprocess.run(['iconutil', '-c', 'icns', icon_dir, '-o', 'PlusEdit.icns'],
                           capture_output=True, text=True)

    # Clean up
    if os.path.exists(icon_dir):
        import shutil
        shutil.rmtree(icon_dir)
    if base_image and os.path.exists(base_image):
        os.remove(base_image)

    if os.path.exists("PlusEdit.icns"):
        print("✓ Notepad-style icon created successfully: PlusEdit.icns")
        return True
    else:
        print("⚠ Warning: Icon creation failed")
        print(f"iconutil output: {result.stderr}")
        return False

if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)

