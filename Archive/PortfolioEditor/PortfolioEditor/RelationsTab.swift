//
//  RelationsTab.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct RelationsTab: View {
    @EnvironmentObject var document: ProjectDocument
    @EnvironmentObject var registry: ProjectRegistry
    @State private var selectedID: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Picker("Add relation", selection: $selectedID) {
                Text("Select…").tag(UUID?.none)
                ForEach(registry.allOpenSummaries, id: \.id) { entry in
                    Text(entry.title).tag(Optional(entry.id))
                }
            }
            .onChange(of: selectedID) { _, newValue in
                guard let id = newValue else { return }
                if !document.model.related.contains(id) {
                    document.model.related.append(id)
                    try? document.write()
                }
            }

            List {
                ForEach(document.model.related, id: \.self) { rid in
                    HStack {
                        Text(registry.resolve(rid)?.model.title ?? rid.uuidString)
                        Spacer()
                        Button("Remove") {
                            if let idx = document.model.related.firstIndex(of: rid) {
                                document.model.related.remove(at: idx)
                                try? document.write()
                            }
                        }
                    }
                }
            }

            Button("Link from JSON…") { addByReadingJSON() }
        }
        .padding(.vertical, 8)
    }

    private func addByReadingJSON() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["json"]
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        if panel.runModal() == .OK, let url = panel.url {
            if let id = try? loadID(from: url) {
                if !document.model.related.contains(id) {
                    document.model.related.append(id)
                    try? document.write()
                }
            }
        }
    }

    private func loadID(from url: URL) throws -> UUID {
        let data = try Data(contentsOf: url)
        struct Minimal: Decodable { let id: UUID }
        return try JSONDecoder().decode(Minimal.self, from: data).id
    }
}
