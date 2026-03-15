//
//  TriageAndPromptsView.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI
import SwiftData

struct TriageAndPromptsView: View {
    @Environment(\.modelContext) private var ctx
    @State var idea: Idea

    private func ensureTriage() -> Triage {
        if idea.triage == nil {
            let t = Triage()
            t.idea = idea
            idea.triage = t
        }
        return idea.triage!
    }

    private func ensureSpec() -> Spec {
        if idea.spec == nil {
            let s = Spec()
            s.idea = idea
            idea.spec = s
        }
        return idea.spec!
    }

    var body: some View {
        Form {
            Section("Stage") { StagePicker(stage: Binding(
                get: { idea.stage }, set: { idea.stage = $0; try? ctx.save() }
            )) }
            Section("Triage") {
                let triage = ensureTriage()
                Stepper("Impact: \(triage.impact)", value: Binding(get: { triage.impact }, set: { triage.impact = $0; try? ctx.save() }), in: 1...5)
                Stepper("Effort: \(triage.effort)", value: Binding(get: { triage.effort }, set: { triage.effort = $0; try? ctx.save() }), in: 1...5)
                Stepper("Confidence: \(triage.confidence)", value: Binding(get: { triage.confidence }, set: { triage.confidence = $0; try? ctx.save() }), in: 1...5)
                Text("Priority: \(computePriority(triage), format: .number.precision(.fractionLength(2)))")
            }
            Section("Prompts") {
                var spec = ensureSpec()
                let qs = questions(for: idea)
                ForEach(qs) { q in
                    TextField(q.prompt, text: Binding(
                        get: { spec[keyPath: q.key] },
                        set: { spec[keyPath: q.key] = $0; try? ctx.save() }
                    ), axis: .vertical).lineLimit(1...6)
                }
            }
            Section {
                Button("Mark Triaged") {
                    let triage = ensureTriage()
                    idea.status = .triaged
                    triage.priority = computePriority(triage)
                    try? ctx.save()
                }.disabled(idea.status != .inbox)
            }
        }
        .navigationTitle(idea.title)
        .onDisappear { try? ctx.save() }
    }
}

func computePriority(_ t: Triage) -> Double {
    let impact = max(1.0, Double(t.impact))
    let confidence = max(1.0, Double(t.confidence))
    let effort = max(1.0, Double(t.effort))
    return (impact * confidence) / effort
}
