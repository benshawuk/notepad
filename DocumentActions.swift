//
//  DocumentActions.swift
//  PlusEdit
//
//  Shared actions for document operations (used by menu commands)
//

import SwiftUI
import AppKit

// Environment key for document actions
struct DocumentActionsKey: EnvironmentKey {
    static let defaultValue: DocumentActions = DocumentActions()
}

extension EnvironmentValues {
    var documentActions: DocumentActions {
        get { self[DocumentActionsKey.self] }
        set { self[DocumentActionsKey.self] = newValue }
    }
}

// Observable object to hold document actions
class DocumentActions: ObservableObject {
    var openFileAction: (() -> Void)?
    var saveFileAction: (() -> Void)?

    func openFile() {
        openFileAction?()
    }

    func saveFile() {
        saveFileAction?()
    }
}

