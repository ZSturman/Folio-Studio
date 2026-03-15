//
//  ProjectDocument.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI
import Combine
import UniformTypeIdentifiers

extension UTType {
    nonisolated static var projectJSON: UTType { .json }
}

@MainActor final class ProjectDocument: ObservableObject, @preconcurrency ReferenceFileDocument {

    typealias Snapshot = ProjectModel
    
    // MARK: - ReferenceFileDocument conformance
    nonisolated static var readableContentTypes: [UTType] { [.projectJSON] }
    nonisolated static var writableContentTypes: [UTType] { [.projectJSON] }

    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            self.model = try decoder.decode(ProjectModel.self, from: data)
        } else {
            self.model = .init()
        }
        self.fileURL = nil
        commonInit()
    }

    // Shared setup for initializers
    private func commonInit() {
        ProjectRegistry.shared.register(self)
        Task { @MainActor in
            ProjectRegistry.shared.activeDocument = self
        }
    }

    func snapshot(contentType: UTType) throws -> Snapshot {
        var snap = model
        snap.updated = Date()
        return snap
    }

    func fileWrapper(snapshot: Snapshot, configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(snapshot)
        return FileWrapper(regularFileWithContents: data)
    }

    // Model
    @Published var model: ProjectModel = .init()

    // File locations
    private(set) var fileURL: URL?              // path to _project.json
    var projectRootURL: URL? { fileURL?.deletingLastPathComponent() }
    var referenceFolderURL: URL? {
        projectRootURL?.appendingPathComponent("Reference Material", isDirectory: true)
    }

    // Lifecycle
    init() {
        commonInit()
    }

    deinit { }

    // Keep file URL in sync with the system's document URL
    func updateFileURL(_ url: URL?) {
        self.fileURL = url
        if let ref = referenceFolderURL {
            try? FileUtil.ensureFolder(at: ref)
        }
    }

    // Read
    func read(from url: URL) throws {
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        self.model = try decoder.decode(ProjectModel.self, from: data)
        self.fileURL = url
        try FileUtil.ensureFolder(at: referenceFolderURL!)
        ProjectRegistry.shared.register(self)
        Task { @MainActor in
            ProjectRegistry.shared.activeDocument = self
        }
    }

    // Write
    func write(to url: URL? = nil) throws {
        guard let fileURL = url ?? self.fileURL else { return }
        var snapshot = model
        snapshot.updated = Date()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(snapshot)
        try data.write(to: fileURL, options: .atomic)
        self.fileURL = fileURL
    }

    // Import items into Reference Material
    @discardableResult
    func importToReference(_ itemURL: URL, tags: [String] = []) throws -> ReferenceItem {
        guard let refDir = referenceFolderURL else { throw CocoaError(.fileNoSuchFile) }
        let copied = try FileUtil.copyItem(itemURL, into: refDir)
        let rel = FileUtil.relativePath(from: projectRootURL!, to: copied)
        let ref = ReferenceItem(path: rel, tags: tags)
        model.reference.append(ref)
        try write()
        return ref
    }

    // Import image to project and add to images array
    func importImage(_ itemURL: URL) throws {
        guard let root = projectRootURL else { throw CocoaError(.fileNoSuchFile) }
        let mediaDir = root.appendingPathComponent("media", isDirectory: true)
        let copied = try FileUtil.copyItem(itemURL, into: mediaDir)
        let rel = FileUtil.relativePath(from: root, to: copied)
        if !model.images.contains(rel) {
            model.images.append(rel)
        }
        try write()
    }
}

