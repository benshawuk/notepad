#!/usr/bin/env python3
#
# create_icon_from_image.py
# Creates an icon from the provided notepad image with transparency
#

import os
import subprocess
import sys

def create_icon_from_image():
    """Create icon from the provided notepad image"""

    source_image = "Icon-notepad.svg.png"

    if not os.path.exists(source_image):
        print(f"Error: {source_image} not found!")
        return False

    print(f"Using source image: {source_image}")

    # Create iconset directory
    icon_dir = "icon.iconset"
    os.makedirs(icon_dir, exist_ok=True)

    # Create all required icon sizes from the source image
    # macOS requires specific naming and sizes
    sizes_config = [
        (16, 16, 32),   # 16x16 and 16x16@2x (32x32)
        (32, 32, 64),   # 32x32 and 32x32@2x (64x64)
        (128, 128, 256), # 128x128 and 128x128@2x (256x256)
        (256, 256, 512), # 256x256 and 256x256@2x (512x512)
        (512, 512, 1024) # 512x512 and 512x512@2x (1024x1024)
    ]

    print("Creating icon sizes...")
    for size_name, std_size, retina_size in sizes_config:
        # Create standard size
        std_path = f'{icon_dir}/icon_{size_name}x{size_name}.png'
        result = subprocess.run(['sips', '-z', str(std_size), str(std_size),
                               source_image, '--out', std_path],
                              capture_output=True)
        if result.returncode != 0:
            print(f"Warning: Failed to create {std_path}")
        else:
            print(f"  ✓ Created {std_path} ({std_size}x{std_size})")

        # Create @2x retina size
        retina_path = f'{icon_dir}/icon_{size_name}x{size_name}@2x.png'
        result = subprocess.run(['sips', '-z', str(retina_size), str(retina_size),
                               source_image, '--out', retina_path],
                              capture_output=True)
        if result.returncode != 0:
            print(f"Warning: Failed to create {retina_path}")
        else:
            print(f"  ✓ Created {retina_path} ({retina_size}x{retina_size})")

    # Verify we have all required files
    required_files = [
        'icon_16x16.png', 'icon_16x16@2x.png',
        'icon_32x32.png', 'icon_32x32@2x.png',
        'icon_128x128.png', 'icon_128x128@2x.png',
        'icon_256x256.png', 'icon_256x256@2x.png',
        'icon_512x512.png', 'icon_512x512@2x.png'
    ]

    missing_files = []
    for filename in required_files:
        if not os.path.exists(os.path.join(icon_dir, filename)):
            missing_files.append(filename)

    if missing_files:
        print(f"Warning: Missing files: {missing_files}")
        return False

    print("\nCreating .icns file...")
    # Create .icns file from iconset
    result = subprocess.run(['iconutil', '-c', 'icns', icon_dir, '-o', 'Notepad.icns'],
                           capture_output=True, text=True)

    if result.returncode != 0:
        print(f"Error creating .icns file: {result.stderr}")
        return False

    # Clean up iconset directory
    import shutil
    shutil.rmtree(icon_dir)

    if os.path.exists("Notepad.icns"):
        size = os.path.getsize("Notepad.icns")
        print(f"✓ Icon created successfully: Notepad.icns ({size:,} bytes)")
        return True
    else:
        print("✗ Failed to create icon file")
        return False

if __name__ == "__main__":
    success = create_icon_from_image()
    sys.exit(0 if success else 1)



