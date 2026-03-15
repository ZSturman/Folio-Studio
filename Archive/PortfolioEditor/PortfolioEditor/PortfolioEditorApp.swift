//
//  PortfolioEditorApp.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

@MainActor
struct PortfolioEditorApp: App {
    @StateObject private var registry = ProjectRegistry.shared

    var body: some Scene {
        DocumentGroup(newDocument: { ProjectDocument() }) { file in
            ContentView()
                .environmentObject(file.document)
                .environmentObject(registry)
                .onAppear {
                    file.document.updateFileURL(file.fileURL)
                }
                .onChange(of: file.fileURL) { _, newURL in
                    file.document.updateFileURL(newURL)
                }
        }
        .commands {
            CommandMenu("Projects") {
                Button("Open Project Root in Finder") {
                    if let url = ProjectRegistry.shared.activeDocument?.projectRootURL {
                        NSWorkspace.shared.activateFileViewerSelecting([url])
                    }
                }
                .disabled(ProjectRegistry.shared.activeDocument == nil)
            }
        }
    }
}
