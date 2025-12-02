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
            // CMD+N for new window is handled automatically by WindowGroup
            // CMD+W for close window is handled automatically by macOS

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

    // Handle application activation (when app becomes active)
    func applicationDidBecomeActive(_ notification: Notification) {
        // If no windows are open, create a new one
        // Note: WindowGroup automatically creates windows, so this may not be needed
        // but we keep it for completeness
    }
}

