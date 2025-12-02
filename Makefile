# Makefile for Notepad - Builds macOS app without Xcode
# Usage: make (builds the app)
#        make clean (removes build artifacts)
#        make icon (generates icon from source image)

APP_NAME = Notepad
APP_BUNDLE = $(APP_NAME).app
BUILD_DIR = build
ICON_SOURCE = Icon-notepad.svg.png
ICON_FILE = Notepad.icns
ICON_TOOLS_DIR = "Icon tools"

# Swift source files
SWIFT_SOURCES = NotepadApp.swift ContentView.swift DocumentActions.swift

# Default target
all: icon app

# Generate icon from source image
icon:
	@echo "Generating icon from $(ICON_SOURCE)..."
	@python3 $(ICON_TOOLS_DIR)/create_icon_from_image.py
	@if [ ! -f $(ICON_FILE) ]; then \
		echo "Error: Failed to create icon"; \
		exit 1; \
	fi
	@echo "✓ Icon created: $(ICON_FILE)"

# Build the macOS app bundle
app: $(ICON_FILE)
	@echo "Building $(APP_NAME)..."
	@mkdir -p $(BUILD_DIR)
	@mkdir -p $(APP_BUNDLE)/Contents/MacOS
	@mkdir -p $(APP_BUNDLE)/Contents/Resources

	@echo "Compiling Swift sources..."
	@swiftc -target arm64-apple-macosx13.0 \
		-o $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME) \
		$(SWIFT_SOURCES) \
		-sdk $(shell xcrun --show-sdk-path --sdk macosx)

	@if [ ! -f $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME) ]; then \
		echo "Error: Compilation failed"; \
		exit 1; \
	fi

	@echo "Setting up app bundle..."
	@cp $(ICON_FILE) $(APP_BUNDLE)/Contents/Resources/AppIcon.icns
	@cp Info.plist $(APP_BUNDLE)/Contents/Info.plist

	@echo "Replacing placeholder values in Info.plist..."
	@/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier com.$(APP_NAME).app" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string com.$(APP_NAME).app" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundleExecutable $(APP_NAME)" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundleExecutable string $(APP_NAME)" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundleName $(APP_NAME)" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundleName string $(APP_NAME)" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundleIconFile AppIcon" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundlePackageType APPL" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundlePackageType string APPL" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :CFBundleDevelopmentRegion en" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :CFBundleDevelopmentRegion string en" $(APP_BUNDLE)/Contents/Info.plist
	@/usr/libexec/PlistBuddy -c "Set :LSMinimumSystemVersion 13.0" $(APP_BUNDLE)/Contents/Info.plist 2>/dev/null || \
	 /usr/libexec/PlistBuddy -c "Add :LSMinimumSystemVersion string 13.0" $(APP_BUNDLE)/Contents/Info.plist

	@echo "Making executable..."
	@chmod +x $(APP_BUNDLE)/Contents/MacOS/$(APP_NAME)

	@echo ""
	@echo "✓ Build complete: $(APP_BUNDLE)"
	@echo "  Run with: open $(APP_BUNDLE)"

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf $(BUILD_DIR)
	@rm -rf $(APP_BUNDLE)
	@rm -rf icon.iconset
	@echo "✓ Clean complete"

# Clean everything including icon
distclean: clean
	@rm -f $(ICON_FILE)
	@echo "✓ Distclean complete"

# Install app to Applications folder (optional)
install: app
	@echo "Installing $(APP_NAME) to /Applications..."
	@cp -R $(APP_BUNDLE) /Applications/
	@echo "✓ Installed to /Applications/$(APP_BUNDLE)"

# Uninstall app from Applications folder
uninstall:
	@echo "Uninstalling $(APP_NAME) from /Applications..."
	@rm -rf /Applications/$(APP_BUNDLE)
	@echo "✓ Uninstalled"

# Phony targets (not files)
.PHONY: all icon app clean distclean install uninstall

