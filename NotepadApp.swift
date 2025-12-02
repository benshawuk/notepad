//
//  NotepadApp.swift
//  Notepad
//
//  Main application entry point and lifecycle management
//

import SwiftUI
import AppKit

@main
struct NotepadApp: App {
    // This ensures the app keeps running even when all windows are closed (macOS style)
    // By default, SwiftUI apps terminate when the last window closes, but we override this behavior
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        // Use Window instead of WindowGroup to prevent automatic new window creation
        // This ensures file opening reuses the existing window
        Window("Notepad", id: "main") {
            ContentView()
                .frame(minWidth: 400, minHeight: 300)
                .environment(\.documentActions, DocumentActions())
        }
        .defaultSize(width: 600, height: 400)
        .commands {
            // File menu commands
            // CMD+W for close window is handled automatically by macOS
            // Note: Using Window instead of WindowGroup prevents automatic new window creation

            // Add File menu items for Open and Save
            CommandGroup(after: .newItem) {
                Button("Open...") {
                    // Post notification to trigger open in active ContentView
                    NotificationCenter.default.post(name: NSNotification.Name("OpenFile"), object: nil)
                }
                .keyboardShortcut("o", modifiers: .command)

                Button("Save") {
                    // Find the active window and trigger save action
                    NotificationCenter.default.post(name: NSNotification.Name("SaveFile"), object: nil)
                }
                .keyboardShortcut("s", modifiers: .command)
            }

            // Edit menu - copy, paste, select all are handled automatically by TextEditor
            // Standard macOS shortcuts (CMD+C, CMD+V, CMD+A) work automatically
        }
        // Default window style - allows multiple windows
        .windowStyle(.automatic)
    }
}

// AppDelegate handles application-level events
// We use it to prevent the app from terminating when all windows are closed
class AppDelegate: NSObject, NSApplicationDelegate {
    // This function is called when the last window is about to close
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Return false to keep the app running (macOS style behavior)
        return false
    }

    // Handle file opening - this prevents new windows from being created when files are opened
    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        // Get the first file URL
        if let filename = filenames.first {
            let url = URL(fileURLWithPath: filename)
            // Post notification to load file in existing window
            NotificationCenter.default.post(
                name: NSNotification.Name("OpenFileURL"),
                object: nil,
                userInfo: ["url": url]
            )
        }
        // Tell the system we handled the file opening
        sender.reply(toOpenOrPrint: .success)
    }
}

