//
//  FileDocumentBridge.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI
import UniformTypeIdentifiers

@MainActor
struct ProjectFileDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.projectJSON] }
    static var writableContentTypes: [UTType] { [.projectJSON] }

    var doc: ProjectDocument

    init() { self.doc = ProjectDocument() }

    init(configuration: ReadConfiguration) throws {
        self.doc = ProjectDocument()
        // Read from the provided FileWrapper's data, since FileWrapper doesn't expose a URL
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        // Bridge via a temporary file because ProjectDocument expects a URL-based API
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("json")
        try data.write(to: tempURL, options: .atomic)
        try doc.read(from: tempURL)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        // Write out using a temporary file and return a regular file wrapper
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("json")
        try doc.write(to: tempURL)
        let data = try Data(contentsOf: tempURL)
        return FileWrapper(regularFileWithContents: data)
    }
}

// Glue typealias used by DocumentGroup in App
typealias ProjectDocumentGroup = ProjectFileDocument

