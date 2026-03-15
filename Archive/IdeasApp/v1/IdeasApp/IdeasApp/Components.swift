//
//  Components.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI

struct StagePicker: View {
    @Binding var stage: Idea.Stage
    var body: some View {
        Picker("Stage", selection: $stage) {
            ForEach(Idea.Stage.allCases, id: \.self) { s in Text(label(s)).tag(s) }
        }.pickerStyle(.segmented)
    }
    func label(_ s: Idea.Stage) -> String {
        switch s {
        case .idea: "Idea"; case .brainstorming: "Brain"; case .outline: "Outline"
        case .drafting: "Draft"; case .revision: "Rev"; case .polishing: "Polish"
        case .feedback: "Feedback"; case .finalDraft: "Final"; case .launch: "Launch"; case .done: "Done"
        }
    }
}

struct FlowChips: View {
    let options: [String]
    @Binding var selection: Set<String>
    var body: some View {
        FlexibleWrap(options) { opt in
            let on = selection.contains(opt)
            Button {
                if on { selection.remove(opt) } else { selection.insert(opt) }
            } label: {
                Text(opt).padding(.horizontal,10).padding(.vertical,6)
                    .background(on ? Color.accentColor.opacity(0.2) : Color.secondary.opacity(0.12))
                    .clipShape(Capsule())
            }.buttonStyle(.plain)
        }
    }
}

struct FlexibleWrap<Content: View>: View {
    let items: [String]
    let content: (String) -> Content
    init(_ items: [String], @ViewBuilder content: @escaping (String) -> Content) {
        self.items = items; self.content = content
    }
    var body: some View {
        var w: CGFloat = 0, h: CGFloat = 0
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(items, id: \.self) { item in
                    content(item)
                        .alignmentGuide(.leading) { d in
                            if w + d.width > geo.size.width { w = 0; h -= d.height }
                            let r = w; if item == items.last { w = 0 }; return r
                        }
                        .alignmentGuide(.top) { _ in
                            let r = h; if item == items.last { h = 0 }; return r
                        }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.frame(minHeight: 44)
    }
}

