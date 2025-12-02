//
//  ContentView.swift
//  Notepad
//
//  Main text editor view with drag & drop support
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
    // Focus state for the text editor - allows us to focus it programmatically
    @FocusState private var isEditorFocused: Bool
    // Environment object for document actions (used by menu commands)
    @Environment(\.documentActions) private var documentActions

    // State variable to hold the text content of the editor
    @State private var text: String = ""

    // State variable to track the current file URL (nil if new/unsaved document)
    @State private var currentFileURL: URL? = nil

    // State variable to track if the document has unsaved changes
    @State private var isDirty: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // Text editor area - takes up all available space
            // onDrop modifier enables drag and drop functionality
            TextEditor(text: $text)
                .font(.system(.body, design: .monospaced)) // Monospaced font like Notepad
                .padding(8) // Small padding around text
                .focused($isEditorFocused) // Allow programmatic focus control
                .onChange(of: text) { _ in
                    // Mark document as dirty (has unsaved changes) when text changes
                    isDirty = true
                    updateWindowTitle()
                }
                .onDrop(of: [.fileURL], isTargeted: nil) { providers in
                    // Handle file drop - this is called when files are dragged onto the editor
                    handleFileDrop(providers: providers)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Handle keyboard shortcuts and window setup
        // Note: Toolbar removed for simplicity - use CMD+O to open, CMD+S to save
        .onAppear {
            // Register actions with environment for menu commands
            documentActions.openFileAction = openFile
            documentActions.saveFileAction = saveFile

            setupKeyboardShortcuts()
            setupWindowDelegate()
            setupMenuNotifications()

            // Set initial window title immediately and after a brief delay (to catch window creation)
            updateWindowTitle()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                updateWindowTitle()
            }
        }
        // Also update title when window becomes key (active)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didBecomeKeyNotification)) { _ in
            updateWindowTitle()
        }
        // Store reference to this view's state for window delegate
        .background(WindowDelegateHelper(isDirty: $isDirty, saveFile: saveFile))
    }

    // MARK: - File Operations

    /// Opens a file using the standard macOS open dialog
    func openFile() {
        // Prevent multiple open dialogs from opening
        // Check if a panel is already open
        guard NSApplication.shared.windows.first(where: { $0 is NSPanel }) == nil else {
            return // Already have a panel open
        }

        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.plainText, .text] // Only allow text files
        panel.canCreateDirectories = false

        // Use runModal - it's simpler and works better for single-window apps
        // The key is that we're loading into the existing window, not creating a new one
        let response = panel.runModal()
        if response == .OK, let url = panel.url {
            // Load file into the current window (not a new one)
            loadFile(from: url)
        }
    }

    /// Saves the current document
    /// If no file URL exists, shows save dialog. Otherwise saves to existing file.
    func saveFile() {
        if let url = currentFileURL {
            // Save to existing file
            saveToFile(url: url)
        } else {
            // Show save dialog for new file
            let panel = NSSavePanel()
            panel.allowedContentTypes = [.plainText]
            panel.nameFieldStringValue = "Untitled.txt"

            if panel.runModal() == .OK {
                if let url = panel.url {
                    saveToFile(url: url)
                    currentFileURL = url
                    updateWindowTitle()
                }
            }
        }
    }

    /// Loads text content from a file URL
    func loadFile(from url: URL) {
        do {
            // Read file contents as UTF-8 string
            let content = try String(contentsOf: url, encoding: .utf8)
            text = content
            currentFileURL = url
            isDirty = false
            updateWindowTitle()

            // Focus the text editor after loading file
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isEditorFocused = true
            }
        } catch {
            // Show error alert if file can't be read
            showErrorAlert(message: "Failed to open file: \(error.localizedDescription)")
        }
    }

    /// Saves text content to a file URL
    func saveToFile(url: URL) {
        do {
            // Write text to file as UTF-8
            try text.write(to: url, atomically: true, encoding: .utf8)
            isDirty = false
            currentFileURL = url
            updateWindowTitle()
        } catch {
            // Show error alert if file can't be saved
            showErrorAlert(message: "Failed to save file: \(error.localizedDescription)")
        }
    }

    // MARK: - Drag & Drop

    /// Handles files dropped onto the text editor
    func handleFileDrop(providers: [NSItemProvider]) -> Bool {
        // Process the first dropped file
        guard let provider = providers.first else { return false }

        // Load the file URL from the provider
        _ = provider.loadObject(ofClass: URL.self) { url, error in
            if let url = url {
                // Check if it's a text file (txt extension or no extension)
                if url.pathExtension == "txt" || url.pathExtension.isEmpty {
                    // Load the file on the main thread
                    DispatchQueue.main.async {
                        // Load into the current window, not a new one
                        self.loadFile(from: url)
                    }
                }
            }
        }

        return true
    }

    // MARK: - Window Management

    /// Updates the window title to show current file name and dirty state
    func updateWindowTitle() {
        // Update window title on main thread
        DispatchQueue.main.async {
            // Try to find the window containing this view
            // We'll update all windows and let macOS figure out which one is active
            for window in NSApplication.shared.windows {
                // Check if this window contains our content by looking for a TextEditor
                // For simplicity, update the main window or first window
                if window.isMainWindow || NSApplication.shared.windows.first == window {
                    let fileName = self.currentFileURL?.lastPathComponent ?? "Untitled"
                    let dirtyIndicator = self.isDirty ? " •" : "" // Show bullet if unsaved
                    window.title = "\(fileName)\(dirtyIndicator)"
                    break // Only update one window
                }
            }
        }
    }

    /// Sets up window delegate to handle close events
    func setupWindowDelegate() {
        // Window delegate is set up via WindowDelegateHelper in the view hierarchy
        // This function is kept for potential future use
    }

    // MARK: - Keyboard Shortcuts

    /// Sets up keyboard shortcuts for common operations
    func setupKeyboardShortcuts() {
        // CMD+W is handled automatically by macOS for closing windows
        // Set up direct keyboard shortcuts as a backup to menu commands
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            if event.modifierFlags.contains(.command) {
                switch event.charactersIgnoringModifiers?.lowercased() {
                case "s":
                    // CMD+S - Save
                    self.saveFile()
                    return nil // Consume the event
                case "o":
                    // CMD+O - Open
                    self.openFile()
                    return nil // Consume the event
                default:
                    break
                }
            }
            return event // Don't consume other events
        }
    }

    /// Sets up notification listeners for menu commands
    func setupMenuNotifications() {
        // Listen for Open File menu command
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("OpenFile"),
            object: nil,
            queue: .main
        ) { _ in
            // Call openFile directly - ContentView is a struct so no retain cycle risk
            openFile()
        }

        // Listen for Open File URL (from app delegate - file double-click or drag)
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("OpenFileURL"),
            object: nil,
            queue: .main
        ) { notification in
            // Load file from URL in userInfo
            if let url = notification.userInfo?["url"] as? URL {
                loadFile(from: url)
            }
        }

        // Listen for Save File menu command
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("SaveFile"),
            object: nil,
            queue: .main
        ) { _ in
            // Call saveFile directly - ContentView is a struct so no retain cycle risk
            saveFile()
        }
    }

    // MARK: - Utilities

    /// Shows an error alert dialog
    func showErrorAlert(message: String) {
        let alert = NSAlert()
        alert.messageText = "Error"
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.runModal()
    }
}

// MARK: - Window Delegate Helper
// This helper view allows us to access the NSWindow and set up the delegate
// It bridges SwiftUI state to AppKit's window delegate system
struct WindowDelegateHelper: NSViewRepresentable {
    @Binding var isDirty: Bool
    let saveFile: () -> Void

    // Create a minimal invisible view that we use to access the window
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        // Set up the window delegate after the view is added to the window hierarchy
        DispatchQueue.main.async {
            if let window = view.window {
                // Check if delegate already exists (to avoid creating multiple)
                if window.delegate == nil || !(window.delegate is DocumentWindowDelegate) {
                    let delegate = DocumentWindowDelegate()
                    // Store references to state via closures
                    delegate.isDirty = { isDirty }
                    delegate.saveAction = saveFile
                    window.delegate = delegate
                }
            }
        }
        return view
    }

    // Update the delegate when state changes
    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async {
            if let window = nsView.window,
               let delegate = window.delegate as? DocumentWindowDelegate {
                // Update closures to capture current state
                delegate.isDirty = { isDirty }
                delegate.saveAction = saveFile
            }
        }
    }
}

// MARK: - Document Window Delegate
// Handles window close events and checks for unsaved changes
class DocumentWindowDelegate: NSObject, NSWindowDelegate {
    // Closure to check if document has unsaved changes
    var isDirty: () -> Bool = { false }

    // Closure to save the document
    var saveAction: () -> Void = {}

    // This is called when the window is about to close
    // Return false to prevent closing, true to allow closing
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        // Check if there are unsaved changes
        if isDirty() {
            // Show alert asking to save
            let alert = NSAlert()
            alert.messageText = "Save changes?"
            alert.informativeText = "You have unsaved changes. Do you want to save them?"
            alert.addButton(withTitle: "Save")
            alert.addButton(withTitle: "Don't Save")
            alert.addButton(withTitle: "Cancel")
            alert.alertStyle = .warning

            // Show alert and handle response
            let response = alert.runModal()
            switch response {
            case .alertFirstButtonReturn: // Save
                saveAction()
                // Wait a moment for save to complete, then allow close
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    // Close will proceed
                }
                return true // Allow close after save
            case .alertSecondButtonReturn: // Don't Save
                return true // Allow close without saving
            case .alertThirdButtonReturn: // Cancel
                return false // Prevent close
            default:
                return false
            }
        }

        // No unsaved changes, allow close
        return true
    }
}
