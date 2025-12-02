#!/usr/bin/env python3
#
# create_icon_python.py
# Creates an icon file for PlusEdit using Python (works without PIL)
#
# This creates a simple but functional icon using only standard library

import os
import subprocess
import tempfile

def create_solid_color_image(size, color_hex, output_path):
    """Create a solid color image using sips"""
    # Convert hex to RGB
    color_hex = color_hex.lstrip('#')
    r = int(color_hex[0:2], 16)
    g = int(color_hex[2:4], 16)
    b = int(color_hex[4:6], 16)

    # Create image using sips
    # sips format: sips --newColor "r g b" --pixelsW width --pixelsH height --out file
    cmd = ['sips', '--newColor', f'{r} {g} {b}',
           '--pixelsW', str(size), '--pixelsH', str(size),
           '--out', output_path]
    subprocess.run(cmd, capture_output=True)

def main():
    # Create iconset directory
    icon_dir = "icon.iconset"
    os.makedirs(icon_dir, exist_ok=True)

    # Create base 1024x1024 image
    base_path = os.path.join(icon_dir, "base.png")
    create_solid_color_image(1024, "#3498DB", base_path)

    if not os.path.exists(base_path):
        print("Error: Could not create base image")
        return False

    # Create all required icon sizes
    # iconutil requires specific naming: icon_SIZExSIZE.png and icon_SIZExSIZE@2x.png
    sizes = [
        (16, 16, 32),   # 16x16 and 16x16@2x (32x32)
        (32, 32, 64),   # 32x32 and 32x32@2x (64x64)
        (128, 128, 256), # 128x128 and 128x128@2x (256x256)
        (256, 256, 512), # 256x256 and 256x256@2x (512x512)
        (512, 512, 1024) # 512x512 and 512x512@2x (1024x1024)
    ]

    for size, std_size, retina_size in sizes:
        # Standard size
        std_path = os.path.join(icon_dir, f"icon_{size}x{size}.png")
        cmd = ['sips', '-z', str(std_size), str(std_size), base_path, '--out', std_path]
        subprocess.run(cmd, capture_output=True)

        # Retina (@2x) size
        retina_path = os.path.join(icon_dir, f"icon_{size}x{size}@2x.png")
        cmd = ['sips', '-z', str(retina_size), str(retina_size), base_path, '--out', retina_path]
        subprocess.run(cmd, capture_output=True)

    # Create .icns file
    cmd = ['iconutil', '-c', 'icns', icon_dir, '-o', 'PlusEdit.icns']
    result = subprocess.run(cmd, capture_output=True, text=True)

    # Clean up
    import shutil
    shutil.rmtree(icon_dir)

    if os.path.exists("PlusEdit.icns"):
        print("Icon created successfully: PlusEdit.icns")
        return True
    else:
        print("Warning: Icon creation failed")
        print(f"iconutil output: {result.stderr}")
        return False

if __name__ == "__main__":
    main()



