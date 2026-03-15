//
//  TagEditorView.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct TagEditorView: View {
    @Binding var tags: [String]
    @State private var input: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                TextField("Add tag", text: $input, onCommit: commit)
                Button("Add") { commit() }.disabled(input.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            Wrap(tags) { tag in
                HStack(spacing: 6) {
                    Text(tag)
                    Button(role: .destructive) {
                        tags.removeAll { $0 == tag }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(RoundedRectangle(cornerRadius: 8).strokeBorder())
            }
        }
    }

    private func commit() {
        let parts = input.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        for p in parts where !tags.contains(p) { tags.append(p) }
        input = ""
    }
}

struct Wrap<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content
    init(_ items: Data, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.items = items
        self.content = content
    }

    @State private var totalHeight: CGFloat = .zero

    var body: some View {
        GeometryReader { geo in
            self.generate(in: geo)
        }
        .frame(height: totalHeight)
    }

    private func generate(in g: GeometryProxy) -> some View {
        var width = CGFloat.zero
        var height = CGFloat.zero

        return ZStack(alignment: .topLeading) {
            ForEach(items, id: \.self) { item in
                content(item)
                    .padding(4)
                    .alignmentGuide(.leading) { d in
                        if abs(width - d.width) > g.size.width {
                            width = 0
                            height -= d.height
                        }
                        let result = width
                        if item == items.last { width = 0 }
                        return result
                    }
                    .alignmentGuide(.top) { d in
                        let result = height
                        if item == items.last { height = 0 }
                        return result
                    }
            }
        }
        .background(
            GeometryReader { _ in
                Color.clear.onAppear {
                    DispatchQueue.main.async { totalHeight = abs(height) }
                }
            }
        )
    }
}
