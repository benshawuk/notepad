# Xcode Project Setup Guide

Follow these steps to set up the PlusEdit project in Xcode:

## 1. Create New Project

1. Open Xcode
2. File → New → Project
3. Select **macOS** → **App**
4. Click **Next**
5. Fill in:
   - **Product Name**: `PlusEdit`
   - **Team**: (your team or personal)
   - **Organization Identifier**: `com.yourname` (or your domain)
   - **Bundle Identifier**: Will be auto-generated
   - **Interface**: **SwiftUI**
   - **Language**: **Swift**
   - **Storage**: **None** (we'll handle file operations ourselves)
6. Click **Next** and choose a location
7. Click **Create**

## 2. Add Source Files

1. Delete the default `ContentView.swift` and `PlusEditApp.swift` (if they exist)
2. Copy the provided files into your project:
   - `PlusEditApp.swift` → Replace any existing app file
   - `ContentView.swift` → Add to project

## 3. Configure App Icon

1. In Xcode, open `Assets.xcassets`
2. Select `AppIcon`
3. Drag `Icon-notepad.svg.png` into the **macOS 512pt 256pt 128pt 32pt 16pt** slot
   - Or create individual sizes if needed
4. The icon should appear in all size slots

## 4. Configure Build Settings

1. Select the **PlusEdit** project in the navigator
2. Select the **PlusEdit** target
3. Go to **Build Settings** tab
4. Search for and set:
   - **Architectures**: `arm64` (Apple Silicon)
   - **Valid Architectures**: `arm64`
   - **macOS Deployment Target**: `13.0` or higher

## 5. Configure Info.plist

1. Select `Info.plist` in the project navigator
2. Add/verify these keys:
   - `LSApplicationCategoryType`: `public.app-category.utilities`
   - `NSSupportsAutomaticTermination`: `NO` (keeps app running)
   - `NSSupportsSuddenTermination`: `NO`
3. Add document types for `.txt` files (see provided `Info.plist` for reference)

## 6. Set Main Entry Point

1. In `PlusEditApp.swift`, ensure `@main` is present
2. Xcode should automatically recognize it as the entry point

## 7. Build and Run

1. Select **My Mac** (or your Mac) as the run destination
2. Press `CMD+R` to build and run
3. The app should launch with a text editor window

## Troubleshooting

### Icon Not Showing
- Make sure the icon file is added to the target (check Target Membership)
- Try cleaning build folder (Product → Clean Build Folder)

### App Terminates on Window Close
- Verify `Info.plist` has `NSSupportsAutomaticTermination` set to `NO`
- Check that `AppDelegate` in `PlusEditApp.swift` returns `false` for `applicationShouldTerminateAfterLastWindowClosed`

### Drag & Drop Not Working
- Ensure the app has proper permissions
- Check that file types are registered in `Info.plist`

### Keyboard Shortcuts Not Working
- macOS handles CMD+W automatically
- CMD+S and CMD+O should work via menu items
- If not, check that menu items are properly configured

## Testing

1. **New Document**: CMD+N should open a new window
2. **Open File**: CMD+O should show open dialog
3. **Save File**: CMD+S should save (or show save dialog for new files)
4. **Close Window**: CMD+W should close window (app stays running)
5. **Drag & Drop**: Drag a `.txt` file onto the editor to open it
6. **Unsaved Changes**: Make changes, try to close - should prompt to save

