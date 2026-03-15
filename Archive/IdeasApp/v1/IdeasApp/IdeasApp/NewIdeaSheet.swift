//
//  NewIdeaSheet.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI
import SwiftData

struct NewIdeaSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    @State private var title = ""
    @State private var notes = ""
    @State private var category: Idea.Category = .creative
    @State private var contentType: Idea.ContentType = .conceptNote
    @State private var mediums: Set<String> = []

    var body: some View {
        NavigationStack {
            Form {
                Section("Idea") {
                    TextField("Title", text: $title)
                    TextField("Notes", text: $notes, axis: .vertical).lineLimit(3...6)
                }
                Section("Category") {
                    Picker("", selection: $category) {
                        ForEach(Idea.Category.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
                    }.pickerStyle(.segmented)
                }
                Section("Content type") {
                    Picker("Type", selection: $contentType) {
                        ForEach(filteredTypes(for: category), id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .onChange(of: notes) { 
                        if let guess = suggestContentType(category: category, text: notes) { contentType = guess }
                    }
                }
                Section("Potential mediums") {
                    let options = MediumLibrary.byCategory[category] ?? []
                    FlowChips(options: options, selection: $mediums)
                }
            }
            .navigationTitle("New Idea")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty else { return }
                        var idea = Idea(title: t, category: category, contentType: contentType)
                        idea.notes = notes
                        idea.potentialMediums = Array(mediums)
                        ctx.insert(idea)
                        try? ctx.save()
                        dismiss()
                    }
                }
            }
        }
    }

    func filteredTypes(for cat: Idea.Category) -> [Idea.ContentType] {
        Idea.ContentType.allCases.filter { ct in
            switch cat {
            case .creative:    return [.completedManuscript,.fullChapter,.draftChapter,.detailedOutline,.sceneSummary,.characterProfile,.settingDescription,.conceptNote,.plotPoint,.dialogueSnippet,.brainstormList,.nightJotting].contains(ct)
            case .software:    return [.featureList,.apiSpec,.uiUxMockup,.prototype,.mvp,.module,.releaseCandidate,.polishedRelease].contains(ct)
            case .hardware:    return [.conceptSketch,.productSpec,.researchInstrument,.consumerReady].contains(ct)
            case .platform:    return [.conceptDoc,.gdd,.mechanicDemo,.tinyJam,.shortIndie,.fullNarrative,.aaaPlan].contains(ct)
            case .scientific:  return [.shortEssay,.longArticle,.researchPaper,.manifestoTheory,.bookExplainer,.theory,.experiment,.simulation,.survey,.dataset,.reviewPaper].contains(ct)
            }
        }
    }
}
