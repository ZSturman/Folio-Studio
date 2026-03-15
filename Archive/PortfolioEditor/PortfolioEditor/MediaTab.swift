//
//  MediaTab.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct MediaTab: View {
    @EnvironmentObject var document: ProjectDocument
    @State private var dropHighlight = false

    var body: some View {
        VStack(alignment: .leading) {
            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 3), spacing: 12) {
                    ForEach(document.model.images, id: \.self) { rel in
                        MediaItemView(relativePath: rel)
                            .contextMenu {
                                Button("Remove") {
                                    if let idx = document.model.images.firstIndex(of: rel) {
                                        document.model.images.remove(at: idx)
                                        try? document.write()
                                    }
                                }
                            }
                    }
                }
                .padding(4)
            }
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(dropHighlight ? Color.accentColor : Color.clear, style: StrokeStyle(lineWidth: 2, dash: [4]))
            )
            .onDrop(of: [.fileURL], isTargeted: $dropHighlight) { providers in
                handleDrop(providers: providers)
            }
        }
        .padding(.vertical, 8)
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        for p in providers where p.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            _ = p.loadObject(ofClass: URL.self) { url, _ in
                guard let url = url, FileUtil.isImage(url) else { return }
                DispatchQueue.main.async {
                    try? document.importImage(url)
                }
            }
        }
        return true
    }
}

struct MediaItemView: View {
    @EnvironmentObject var document: ProjectDocument
    let relativePath: String

    var body: some View {
        let url = document.projectRootURL?.appendingPathComponent(relativePath)
        ZStack {
            if let url, let nsimg = NSImage(contentsOf: url) {
                Image(nsImage: nsimg)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .clipped()
            } else {
                Rectangle().frame(height: 120).overlay(Text("Missing"))
            }
        }
        .cornerRadius(8)
    }
}
