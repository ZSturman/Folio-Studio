//
//  MacInboxView.swift
//  IdeasMac
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI
import SwiftData

struct MacInboxView: View {
    @Environment(\.modelContext) private var ctx
    @Query(filter: #Predicate<Idea> { $0.statusRaw != "promoted" },
           sort: \Idea.createdAt, order: .reverse) private var ideas: [Idea]
    @State private var projectsFolder: URL?

    var body: some View {
        VStack {
            List(ideas) { idea in
                HStack {
                    VStack(alignment: .leading) {
                        Text(idea.title).font(.headline)
                        Text("\(idea.category.rawValue.capitalized) • \(idea.contentType.rawValue)")
                            .font(.caption).foregroundStyle(.secondary)
                        if !idea.potentialMediums.isEmpty {
                            Text(idea.potentialMediums.joined(separator: ", "))
                                .font(.caption2).foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Text("\(completionEstimate(for: idea))%").font(.caption2)
                    Button("Promote") { promote(idea: idea) }.disabled(!canPromote(idea))
                }
            }
        }
        .frame(minWidth: 720, minHeight: 460)
        .toolbar { Button("Choose Projects Folder") { projectsFolder = pickOrRestoreFolder() } }
        .onAppear { _ = pickOrRestoreFolder() }
    }

    func canPromote(_ idea: Idea) -> Bool {
        guard let spec = idea.spec else { return false }
        switch idea.category {
        case .software:
            return !spec.v0Features.isEmpty && !spec.user.isEmpty
        case .hardware:
            return !spec.componentsHW.isEmpty && !spec.manufacturabilityHW.isEmpty
        case .platform:
            return !spec.systemDiagram.isEmpty && !spec.interfaces.isEmpty
        case .creative:
            return !spec.premise.isEmpty
        case .scientific:
            return !spec.researchQuestion.isEmpty && !spec.hypothesis.isEmpty
        }
    }

    func promote(idea: Idea) {
        guard let folder = pickOrRestoreFolder() else { return }
        do {
            let dir = try Scaffold.make(for: idea, under: folder)
            let bm = try dir.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
            idea.project = ProjectLink(folderBookmark: bm, entryPath: dir.appendingPathComponent("README.md").path)
            idea.status = .promoted
            try ctx.save()
            NSWorkspace.shared.activateFileViewerSelecting([dir])
        } catch { NSAlert(error: error).runModal() }
    }

    @discardableResult
    func pickOrRestoreFolder() -> URL? {
        if let data = UserDefaults.standard.data(forKey: "ProjectsFolderBookmark") {
            var stale = false
            if let url = try? URL(resolvingBookmarkData: data, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &stale),
               url.startAccessingSecurityScopedResource() { projectsFolder = url; return url }
        }
        let p = NSOpenPanel()
        p.canChooseDirectories = true; p.canChooseFiles = false; p.allowsMultipleSelection = false
        guard p.runModal() == .OK, let url = p.url else { return nil }
        let bm = try? url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        if let bm { UserDefaults.standard.set(bm, forKey: "ProjectsFolderBookmark") }
        _ = url.startAccessingSecurityScopedResource()
        projectsFolder = url
        return url
    }
}

