import Foundation
import SwiftUI

struct ClassificationTab: View {
    @ObservedObject var wiz: WizardCoordinator
    let config: Config

    @State private var showDomainInfo: Bool = true

    // New Domain/Classification Helpers (mirroring StepB)
    @State private var creativeOtherCategory: String = ""
    @State private var creativeOtherGenre: String = ""
    @State private var creativeOtherMedium: String = ""
    @State private var expositoryTopicsSelection: Set<String> = []
    @State private var expositoryOtherTopic: String = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                DisclosureGroup(isExpanded: $showDomainInfo) {
                    VStack(alignment: .leading, spacing: 10) {
                        // Domain picker
                        let domains = Array(config.domain_categories.keys).sorted()
                        Picker("Domain", selection: Binding<String>(
                            get: {
                                let current = wiz.project.domain
                                if domains.contains(current) {
                                    return current
                                } else {
                                    return domains.first ?? ""
                                }
                            },
                            set: { newDomain in
                                // Reset dependent fields when domain changes
                                wiz.project.domain = newDomain
                                wiz.project.category = nil
                                wiz.project.mediums = []
                                wiz.project.genres = []
                                wiz.project.topics = []
                            }
                        )) {
                            ForEach(domains, id: \.self) { d in
                                Text(d).tag(d)
                            }
                        }
                        .pickerStyle(.menu)
                        .help("Change the domain for this project.")

                        // Category + domain-specific fields
                        Group {
                            switch (wiz.project.domain) {
                            case "Creative":
                                creativeSection
                            case "Technology":
                                technologySection
                            case "Expository":
                                expositorySection
                            default:
                                EmptyView()
                            }
                        }
                    }
                } label: {
                    Text("Domain & Classification")
                }
            }
            .padding()
            .onAppear {
                // Seed expository topics selection from project, preserving prior choices
                expositoryTopicsSelection = Set(wiz.project.topics)
            }
        }
    }

    // MARK: - Sections copied from StepB

    @ViewBuilder
    private var creativeSection: some View {
        // Category for Creative
        let creativeCategories = ["Story","Game","Article","Other"]
        let currentCreative = wiz.project.category ?? ""
        Picker("Category", selection: Binding(get: {
            creativeCategories.contains(currentCreative) ? currentCreative : "Other"
        }, set: { wiz.project.category = $0 })) {
            ForEach(creativeCategories, id: \.self) { Text($0).tag($0) }
        }
        .pickerStyle(.menu)

        if (wiz.project.category ?? "") == "Other" {
            TextField("Custom category", text: Binding(get: { creativeOtherCategory }, set: { newVal in
                creativeOtherCategory = newVal
                wiz.project.category = newVal
            }))
            .textFieldStyle(.roundedBorder)
            .frame(maxWidth: 420)
        }

        // Genres (multi-select)
        MultiPickerInline(title: "Genres",
                          all: config.creative_genres,
                          selection: Binding(get: { Set(wiz.project.genres) }, set: { wiz.project.genres = Array($0) }))
        if wiz.project.genres.contains("Other") {
            HStack(spacing: 8) {
                TextField("Custom genre", text: $creativeOtherGenre)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 420)
                    .submitLabel(.done)
                    .onSubmit {
                        let trimmed = creativeOtherGenre.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        var current = Set(wiz.project.genres)
                        current.insert(trimmed)
                        wiz.project.genres = Array(current)
                        creativeOtherGenre = ""
                    }
                Button("Add") {
                    let trimmed = creativeOtherGenre.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    var current = Set(wiz.project.genres)
                    current.insert(trimmed)
                    wiz.project.genres = Array(current)
                    creativeOtherGenre = ""
                }
                .disabled(creativeOtherGenre.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.bordered)
            }
        }

        // Mediums depend on category
        let mediums = creativeMediumsForCategory(wiz.project.category ?? "")
        MultiPickerInline(title: "Medium(s)",
                          all: mediums,
                          selection: Binding(get: { Set(wiz.project.mediums) }, set: { wiz.project.mediums = Array($0) }))
        if mediums.contains("Other") && wiz.project.mediums.contains("Other") {
            HStack(spacing: 8) {
                TextField("Custom medium", text: $creativeOtherMedium)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 420)
                    .submitLabel(.done)
                    .onSubmit {
                        let trimmed = creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        var current = Set(wiz.project.mediums)
                        current.insert(trimmed)
                        wiz.project.mediums = Array(current)
                        creativeOtherMedium = ""
                    }
                Button("Add") {
                    let trimmed = creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    var current = Set(wiz.project.mediums)
                    current.insert(trimmed)
                    wiz.project.mediums = Array(current)
                    creativeOtherMedium = ""
                }
                .disabled(creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.bordered)
            }
        }
    }

    @ViewBuilder
    private var technologySection: some View {
        let techCategories = config.domain_categories["Technology"] ?? []
        let currentTech = wiz.project.category ?? ""
        Picker("Category", selection: Binding(get: {
            techCategories.contains(currentTech) ? currentTech : (techCategories.first ?? "")
        }, set: { wiz.project.category = $0 })) {
            ForEach(techCategories, id: \.self) { Text($0).tag($0) }
        }
        .pickerStyle(.menu)

        let mediums = techMediumsForTechCategory(wiz.project.category ?? "")
        MultiPickerInline(title: "Medium(s)",
                          all: mediums,
                          selection: Binding(get: { Set(wiz.project.mediums) }, set: { wiz.project.mediums = Array($0) }))
        if mediums.contains("Other") && wiz.project.mediums.contains("Other") {
            HStack(spacing: 8) {
                TextField("Custom medium", text: $creativeOtherMedium)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 420)
                    .submitLabel(.done)
                    .onSubmit {
                        let trimmed = creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        var current = Set(wiz.project.mediums)
                        current.insert(trimmed)
                        wiz.project.mediums = Array(current)
                        creativeOtherMedium = ""
                    }
                Button("Add") {
                    let trimmed = creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    var current = Set(wiz.project.mediums)
                    current.insert(trimmed)
                    wiz.project.mediums = Array(current)
                    creativeOtherMedium = ""
                }
                .disabled(creativeOtherMedium.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.bordered)
            }
        }
    }

    @ViewBuilder
    private var expositorySection: some View {
        let expoCategories = config.domain_categories["Expository"] ?? []
        let currentExpo = wiz.project.category ?? ""
        Picker("Category", selection: Binding(get: {
            expoCategories.contains(currentExpo) ? currentExpo : (expoCategories.first ?? "")
        }, set: { wiz.project.category = $0 })) {
            ForEach(expoCategories, id: \.self) { Text($0).tag($0) }
        }
        .pickerStyle(.menu)

        // Topics multi-select; persist as array in `topics`
        MultiPickerInline(title: "Topics",
                          all: config.expository_topics + ["Other"],
                          selection: Binding(get: { expositoryTopicsSelection }, set: { expositoryTopicsSelection = $0; wiz.project.topics = Array(expositoryTopicsSelection.filter { $0 != "Other" }).sorted() }))
        if expositoryTopicsSelection.contains("Other") {
            HStack(spacing: 8) {
                TextField("Custom topic", text: $expositoryOtherTopic)
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 420)
                    .submitLabel(.done)
                    .onSubmit {
                        let trimmed = expositoryOtherTopic.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else { return }
                        expositoryTopicsSelection.insert(trimmed)
                        wiz.project.topics = Array(expositoryTopicsSelection.filter { $0 != "Other" }).sorted()
                        expositoryOtherTopic = ""
                    }
                Button("Add") {
                    let trimmed = expositoryOtherTopic.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !trimmed.isEmpty else { return }
                    expositoryTopicsSelection.insert(trimmed)
                    wiz.project.topics = Array(expositoryTopicsSelection.filter { $0 != "Other" }).sorted()
                    expositoryOtherTopic = ""
                }
                .disabled(expositoryOtherTopic.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Helpers copied from StepB

    private func creativeMediumsForCategory(_ category: String) -> [String] {
        switch category {
        case "Story":
            var list = config.creative_story_mediums
            if !list.contains("Other") { list.append("Other") }
            return list
        case "Game":
            var list = config.game_mediums
            if !list.contains("Other") { list.append("Other") }
            return list
        case "Article":
            var list = config.creative_article_mediums
            if !list.contains("Other") { list.append("Other") }
            return list
        default:
            var list = config.script_mediums
            if !list.contains("Other") { list.append("Other") }
            return list
        }
    }

    private func techMediumsForTechCategory(_ techCategory: String) -> [String] {
        let baseSoftware = config.tech_mediums
        let baseHardware = config.hardware_mediums
        switch techCategory {
        case let s where s.lowercased().contains("soft"):
            var list = baseSoftware
            if !list.contains("Other") { list.append("Other") }
            return list
        case let s where s.lowercased().contains("hard"):
            var list = baseHardware
            if !list.contains("Other") { list.append("Other") }
            return list
        case let s where s.lowercased().contains("system"):
            var list = baseSoftware + baseHardware.filter { !baseSoftware.contains($0) }
            if !list.contains("Other") { list.append("Other") }
            return list
        default:
            var list = baseSoftware
            if !list.contains("Other") { list.append("Other") }
            return list
        }
    }
}

