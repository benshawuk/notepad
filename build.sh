#!/bin/bash
# Build script for PlusEdit
# Compiles the app for macOS Apple Silicon

echo "Building PlusEdit for macOS (Apple Silicon)..."

# Check if we're in an Xcode project or need to use Swift Package Manager
if [ -f "PlusEdit.xcodeproj/project.pbxproj" ]; then
    echo "Building with Xcode..."
    xcodebuild -project PlusEdit.xcodeproj \
               -scheme PlusEdit \
               -configuration Release \
               -arch arm64 \
               -derivedDataPath build
else
    echo "Note: Xcode project not found. Please create an Xcode project first."
    echo "See README.md for instructions."
fi

