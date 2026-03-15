//
//  ReferenceTab.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ReferenceTab: View {
    @EnvironmentObject var document: ProjectDocument
    @State private var dropHighlight = false
    @State private var filterText = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                TextField("Filter by name or tag", text: $filterText)
                Button("Add…") { pickAndAdd() }
            }

            List {
                ForEach(filteredReferences) { item in
                    ReferenceRowView(item: item)
                }
                .onDelete(perform: delete)
            }
            .onDrop(of: [.fileURL], isTargeted: $dropHighlight) { providers in
                handleDrop(providers: providers)
            }
        }
        .padding(.vertical, 8)
    }

    private var filteredReferences: [ReferenceItem] {
        if filterText.isEmpty { return document.model.reference }
        let q = filterText.lowercased()
        return document.model.reference.filter { ref in
            ref.path.lowercased().contains(q) || ref.tags.contains(where: { $0.lowercased().contains(q) })
        }
    }

    private func delete(at offsets: IndexSet) {
        document.model.reference.remove(atOffsets: offsets)
        try? document.write()
    }

    private func pickAndAdd() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true
        if panel.runModal() == .OK {
            for url in panel.urls {
                _ = try? document.importToReference(url)
            }
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for p in providers where p.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            _ = p.loadObject(ofClass: URL.self) { url, _ in
                guard let url = url else { return }
                DispatchQueue.main.async {
                    _ = try? document.importToReference(url)
                }
            }
        }
        return true
    }
}

struct ReferenceRowView: View {
    @EnvironmentObject var document: ProjectDocument
    @State var item: ReferenceItem
    @State private var newTag = ""

    var body: some View {
        HStack {
            Image(systemName: "doc")
            VStack(alignment: .leading) {
                Text(item.path).font(.headline)
                TagEditorView(tags: Binding(
                    get: { item.tags },
                    set: { item.tags = $0; updateModel() }
                ))
            }
            Spacer()
            Button("Open") { openItem() }
        }
        .onAppear { syncFromModel() }
    }

    private func syncFromModel() {
        if let idx = document.model.reference.firstIndex(where: { $0.id == item.id }) {
            item = document.model.reference[idx]
        }
    }

    private func updateModel() {
        guard let idx = document.model.reference.firstIndex(where: { $0.id == item.id }) else { return }
        document.model.reference[idx] = item
        try? document.write()
    }

    private func openItem() {
        guard let root = document.projectRootURL else { return }
        let url = root.appendingPathComponent(item.path)
        NSWorkspace.shared.open(url)
    }
}
