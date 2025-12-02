#!/usr/bin/env python3
#
# create_icon_keep_base.py
# Creates a Notepad-like icon for PlusEdit and keeps the base image
#

import os
import subprocess
import sys

def create_notepad_icon():
    """Create a notepad-style icon using Python PIL"""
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
            subprocess.check_call([sys.executable, "-m", "pip", "install", "Pillow", "--break-system-packages", "--quiet"])
            return create_notepad_icon()
        except:
            print("Could not install Pillow.")
            return None

if __name__ == "__main__":
    base_image = create_notepad_icon()
    if base_image:
        print(f"✓ Base image saved: {base_image}")
        print("  You can now use fix_icon.sh to create the .icns file")
    else:
        print("✗ Failed to create base image")
        sys.exit(1)



