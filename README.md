# Notepad

A lightweight, simple text editor for macOS - inspired by Windows Notepad.

## Features

- **Simple Interface**: Clean, minimal text editor with monospaced font
- **File Operations**: Open, save, and close text files
- **Edit Operations**: Copy, paste, select all (standard macOS shortcuts)
- **Drag & Drop**: Drop `.txt` files onto the editor to open them
- **Keyboard Shortcuts**:
  - `CMD+W`: Close window
  - `CMD+S`: Save file
  - `CMD+O`: Open file
  - `CMD+N`: New window
- **macOS Behavior**: App stays running when last window is closed
- **Unsaved Changes**: Prompts to save before closing windows with unsaved changes

## Building

### Using Make (Recommended - No Xcode Required)

Simply run:

```bash
make
```

This will:

1. Generate the icon from `Icon-notepad.svg.png`
2. Compile the Swift sources
3. Create the `PlusEdit.app` bundle with icon and Info.plist

To run the app:

```bash
open PlusEdit.app
```

Other make targets:

- `make clean` - Remove build artifacts
- `make distclean` - Remove everything including icon
- `make icon` - Generate icon only
- `make install` - Install to /Applications
- `make uninstall` - Remove from /Applications

### Using Xcode

1. Open Xcode
2. Create a new macOS App project
3. Set the project name to "PlusEdit"
4. Copy the Swift files into your project:
   - `PlusEditApp.swift` (set as main entry point)
   - `ContentView.swift`
5. Add the icon `Icon-notepad.svg.png` to Assets.xcassets as `AppIcon`
6. Configure the project:
   - Set deployment target to macOS 13.0+
   - Set architecture to Apple Silicon (arm64)
   - Configure Info.plist with the provided settings
7. Build and run (`CMD+R`)

See `XCODE_SETUP.md` for detailed Xcode setup instructions.

## Project Structure

- `PlusEditApp.swift`: Main application entry point and lifecycle
- `ContentView.swift`: Text editor view with all functionality
- `Info.plist`: Application configuration
- `Icon-notepad.svg.png`: Application icon

## Code Organization

The codebase is organized with clear comments explaining each section:

- **File Operations**: Open, save, load file functions
- **Drag & Drop**: File drop handling
- **Window Management**: Title updates and close handling
- **Keyboard Shortcuts**: Shortcut setup
- **Utilities**: Helper functions

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 14.0 or later
- Apple Silicon (arm64) or Intel Mac

## License

Free to use and modify.
