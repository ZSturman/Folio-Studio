//
//  StepB_GeneralInfoView.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation
import SwiftUI
#if os(macOS)
import AppKit
#endif

struct GeneralInfoTab: View {
    @EnvironmentObject var app: AppState
    @ObservedObject var wiz: WizardCoordinator
    let config: Config
    let projectDir: URL

    @State private var titleDraft: String = ""
    @State private var subtitleDraft: String = ""
    @State private var summaryDraft: String = ""
    @State private var newTagText: String = ""
    @State private var subStatusOtherText: String = ""
    @State private var subStatusSelection: String = ""
    @State private var visibilitySelection: String = ""

    // Added states
    @State private var starredDraft: Bool = false
    @State private var descriptionDraft: String = ""
    @State private var storyDraft: String = ""
    @State private var createdAtDraft: Date = Date()
    @State private var updatedAtDraft: Date = Date()
    @State private var createdAtEditable: Bool = false

    // overview.md editing
    @State private var showOverviewEditor: Bool = false
    @State private var overviewText: String = ""
    @State private var overviewExists: Bool = false
    @State private var isSavingOverview: Bool = false

    // JSON viewing
    @State private var showJSONViewer: Bool = false
    @State private var jsonViewerText: String = ""
    @State private var isLoadingJSON: Bool = false

    // New states for domain and all tags toggle
    @State private var showAllTags: Bool = false
    @State private var domainTags: Set<String> = []

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 16, verticalSpacing: 12) {

                    GridRow {
                        Text("Featured")
                        Toggle("", isOn: $starredDraft)
                            .accessibilityLabel("Starred or important project toggle")
                            .onChange(of: starredDraft) { _, newValue in
                                wiz.project.starred = newValue
                            }
                    }

                    GridRow {
                        Text("Title")
                        TextField("", text: $titleDraft)
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 420)
                            .onChange(of: titleDraft) { _, newValue in
                                wiz.project.title = newValue
                            }
                    }
                    GridRow {
                        Text("Subtitle")
                        TextField("", text: $subtitleDraft)
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 420)
                            .onChange(of: subtitleDraft) { _, newValue in
                                wiz.project.subtitle = newValue
                            }
                    }

                    GridRow {
                        Text("Summary")
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Spacer()
                                // Show JSON viewer button if the project JSON exists
                                if FileManager.default.fileExists(atPath: projectJSONURL.path) {
                                    Button {
                                        openProjectJSON()
                                    } label: {
                                        Label("View JSON", systemImage: "curlybraces.square")
                                    }
                                }
                                if overviewExists {
                                    Button {
                                        openOverview()
                                    } label: {
                                        Label("View overview", systemImage: "doc.text.magnifyingglass")
                                    }
                                } else {
                                    Button {
                                        createOverview()
                                    } label: {
                                        Label("Create overview", systemImage: "doc.badge.plus")
                                    }
                                }
                            }
                            TextEditor(text: $summaryDraft)
                                .onChange(of: summaryDraft) { _, newValue in
                                    wiz.project.summary = newValue
                                }
                                .frame(minHeight: 100, maxHeight: 160)
                                .background(Color.secondary.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25)))
                                .accessibilityLabel("Project summary")
                                .font(.body)
                        }
                        .frame(maxWidth: 600)
                    }

                    // Added Description field below Summary
                    GridRow {
                        Text("Description")
                        TextEditor(text: $descriptionDraft)
                            .onChange(of: descriptionDraft) { _, newValue in
                                wiz.project.description = newValue
                            }
                            .frame(minHeight: 100, maxHeight: 160)
                            .background(Color.secondary.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25)))
                            .accessibilityLabel("Project description")
                            .font(.body)
                            .help("Provide a paragraph or more describing the project.")
                            .frame(maxWidth: 600)
                    }

                    // Added Story field below Description
                    GridRow {
                        Text("Story")
                        TextEditor(text: $storyDraft)
                            .onChange(of: storyDraft) { _, newValue in
                                wiz.project.story = newValue
                            }
                            .frame(minHeight: 80, maxHeight: 140)
                            .background(Color.secondary.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.25)))
                            .accessibilityLabel("Project story")
                            .font(.body)
                            .help("Optional personal or anecdotal information about the project.")
                            .frame(maxWidth: 600)
                    }

                    GridRow {
                        Text("Visibility")
                        let visPairs = config.visibility.sorted { $0.key < $1.key }
                        Picker("", selection: $visibilitySelection) {
                            ForEach(visPairs, id: \.key) { key, label in
                                Text(label).tag(key)
                            }
                        }
                        .pickerStyle(.segmented)
                        .onChange(of: visibilitySelection) { _, newVal in
                            // Propagate changes to the model outside of view update passes
                            wiz.project.visibility = newVal
                        }
                    }
                    if wiz.project.visibility.lowercased() == "public" && summaryDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                            Text("A brief summary (2–3 sentences) is required for Public projects before saving.")
                                .foregroundStyle(.secondary)
                        }
                    }

                    GridRow {
                        Text("Status")
                        Picker("", selection: Binding(get: { wiz.project.status }, set: { wiz.updateStatus($0) })) {
                            ForEach(MainStatus.allCases, id: \.self) { s in
                                Text(s.rawValue.replacingOccurrences(of: "_", with: " ").capitalized).tag(s)
                            }
                        }
                        .pickerStyle(.radioGroup)
                    }
                    GridRow {
                        Text("Sub-status")
                        VStack(alignment: .leading, spacing: 6) {
                            let opts = SubStatusOptions.options(for: wiz.project.status, domain: wiz.project.domain)
                            if opts.isEmpty {
                                Text("N/A").foregroundStyle(.secondary)
                            } else {
                                // Compute the effective selection from project value if needed
                                let selection = Binding<String>(
                                    get: {
                                        let current = wiz.project.subStatus ?? ""
                                        let values = Set(opts.map { $0.value })
                                        if current.isEmpty { return opts.first?.value ?? "" }
                                        if values.contains(current) { return current }
                                        return "other"
                                    },
                                    set: { newVal in
                                        subStatusSelection = newVal
                                        if newVal == "other" {
                                            let current = wiz.project.subStatus ?? ""
                                            let values = Set(opts.map { $0.value })
                                            if !values.contains(current) {
                                                subStatusOtherText = current
                                            }
                                        } else {
                                            wiz.project.subStatus = newVal
                                            subStatusOtherText = ""
                                        }
                                    }
                                )

                                Picker("", selection: selection) {
                                    ForEach(opts, id: \.value) { o in
                                        Text(o.label).tag(o.value)
                                    }
                                }
                                .pickerStyle(.segmented)

                                if selection.wrappedValue == "other" {
                                    TextField("Describe…", text: Binding(get: { subStatusOtherText }, set: { newVal in
                                        subStatusOtherText = newVal
                                        wiz.project.subStatus = newVal
                                    }))
                                    .textFieldStyle(.roundedBorder)
                                    .frame(maxWidth: 420)
                                }
                            }
                        }
                    }

                    // Added Created At and Updated At section
                    GridRow {
                        Text("Created At")
                        HStack(spacing: 12) {
                            DatePicker(
                                "",
                                selection: $createdAtDraft,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .labelsHidden()
                            .disabled(!createdAtEditable)
                            .accessibilityLabel("Created at date and time picker")

                            if wiz.project.reviewed != .bool(false) && !createdAtEditable {
                                Button("Edit") {
                                    createdAtEditable = true
                                }
                                .controlSize(.small)
                                .accessibilityLabel("Enable editing Created At date")
                            }
                        }
                    }
                    GridRow {
                        Text("Updated At")
                        DatePicker(
                            "",
                            selection: $updatedAtDraft,
                            displayedComponents: [.date, .hourAndMinute]
                        )
                        .labelsHidden()
                        .accessibilityLabel("Updated at date and time picker")
                    }

                    GridRow {
                        Text("Tags")
                        VStack(alignment: .leading, spacing: 8) {
                            // Current tags chips
                            WrapHStack(spacing: 6) {
                                ForEach(wiz.project.tags, id: \.self) { t in
                                    HStack(spacing: 4) {
                                        Text(t)
                                        Button(role: .destructive) { wiz.project.tags.removeAll { $0 == t } } label: { Image(systemName: "xmark.circle.fill") }
                                            .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.secondary.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                }
                            }
                            // Add tag field with suggestions
                            HStack {
                                TextField("Add tag", text: $newTagText, onCommit: { addTag() })
                                    .textFieldStyle(.roundedBorder)
                                    .frame(width: 240)
                                Button("Add") { addTag() }.disabled(newTagText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            if app.isLoadingTags {
                                HStack(spacing: 6) {
                                    ProgressView()
                                        .controlSize(.small)
                                    Text("Loading tags...")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            if !showAllTags && domainTags.isEmpty && !app.isLoadingTags {
                                Text("No tags found in this domain yet.")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            let suggestions: [String] = {
                                let set = showAllTags ? app.allTags : domainTags
                                return Array(set).sorted()
                            }()
                            if !suggestions.isEmpty {
                                HStack {
                                    Text("Suggestions").font(.caption).foregroundStyle(.secondary)
                                    Spacer()
                                    Button(showAllTags ? "Show domain tags" : "Show all tags") {
                                        showAllTags.toggle()
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }
                                WrapHStack(spacing: 6) {
                                    ForEach(suggestions, id: \.self) { s in
                                        Button(action: { if !wiz.project.tags.contains(s) { wiz.project.tags.append(s) } }) {
                                            Text(s)
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background(Color.secondary.opacity(0.08))
                                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                        }
                                        .buttonStyle(.plain)
                                    }
                                }
                            }
                        }
                    }
                }
                .controlSize(.large)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
        .onAppear {
            reseedFromProjectAndConfig()
        }
        .onChange(of: projectDir) {
            reseedFromProjectAndConfig()
        }
        .onChange(of: wiz.project.id) { _, _ in
            // When a different project is selected (new id), reseed all local UI state
            reseedFromProjectAndConfig()
        }
        .onChange(of: wiz.project) { _, _ in
            // Only refresh overview state and load overview, but do NOT reset drafts during editing
            refreshOverviewState()
            loadOverviewIfNeeded()
            do {
                let opts = SubStatusOptions.options(for: wiz.project.status, domain: wiz.project.domain)
                let cur = wiz.project.subStatus ?? ""
                let values = Set(opts.map { $0.value })
                if values.contains(cur) {
                    subStatusSelection = cur
                    subStatusOtherText = ""
                } else if !cur.isEmpty {
                    subStatusSelection = "other"
                    subStatusOtherText = cur
                } else {
                    subStatusSelection = opts.first?.value ?? ""
                    subStatusOtherText = ""
                }
            }
            // Keep local visibility selection in sync with project changes
            do {
                let visPairs = config.visibility.sorted { $0.key < $1.key }
                let keys = visPairs.map { $0.key }
                let cur = wiz.project.visibility.lowercased()
                if keys.contains(cur) {
                    visibilitySelection = cur
                } else if visibilitySelection.isEmpty {
                    visibilitySelection = keys.first ?? ""
                }
            }

            // Sync starred, description, story drafts from project (to reflect any external changes)
            starredDraft = wiz.project.starred
            descriptionDraft = wiz.project.description
            storyDraft = wiz.project.story

            // Sync createdAtEditable flag per reviewed state logic
            if wiz.project.reviewed != .bool(false) && !createdAtEditable {
                createdAtEditable = false
            }

            // Sync createdAtDraft and updatedAtDraft from project values (but do not overwrite if editing)
            // We do this only if not currently editing createdAt (to avoid overwriting user input)
            if !createdAtEditable {
                createdAtDraft = wiz.project.createdAt
            }
            updatedAtDraft = wiz.project.updatedAt
        }

        // Propagate changes in createdAtDraft to wiz.project.createdAt, only if editable
        .onChange(of: createdAtDraft) { _, newValue in
            if createdAtEditable {
                wiz.project.createdAt = newValue
            }
        }
        // Propagate changes in updatedAtDraft to wiz.project.updatedAt
        .onChange(of: updatedAtDraft) { _, newValue in
            wiz.project.updatedAt = newValue
        }
        // Refresh domain tags when loading tags completes
        .onChange(of: app.isLoadingTags) { _, _ in
            // When global tag scan finishes, refresh domain-specific tags as well
            refreshDomainTags()
        }

        // Propagate changes in starredDraft, descriptionDraft, storyDraft handled inline on toggle/TextEditor .onChange

        .sheet(isPresented: $showOverviewEditor) {
            MarkdownEditorSheet(text: $overviewText,
                                isSaving: $isSavingOverview,
                                filename: .constant("overview.md"),
                                showFilenameField: false) { text, _ in
                saveOverview(text)
            }
            .frame(minWidth: 600, minHeight: 400)
        }
        .sheet(isPresented: $showJSONViewer) {
            JSONViewerSheet(text: jsonViewerText, filename: "_project.json", isLoading: isLoadingJSON)
                .frame(minWidth: 600, minHeight: 400)
        }
    }

    // MARK: - Reseed helper when switching projects
    private func reseedFromProjectAndConfig() {
        // Basic string/bool drafts
        titleDraft = wiz.project.title
        subtitleDraft = wiz.project.subtitle
        summaryDraft = wiz.project.summary
        starredDraft = wiz.project.starred
        descriptionDraft = wiz.project.description
        storyDraft = wiz.project.story

        // Visibility selection from config + project
        let visPairs = config.visibility.sorted { $0.key < $1.key }
        let keys = visPairs.map { $0.key }
        let curVis = wiz.project.visibility.lowercased()
        if keys.contains(curVis) { visibilitySelection = curVis } else { visibilitySelection = keys.first ?? "" }

        // Sub-status selection based on current status/domain
        do {
            let opts = SubStatusOptions.options(for: wiz.project.status, domain: wiz.project.domain)
            let cur = wiz.project.subStatus ?? ""
            let values = Set(opts.map { $0.value })
            if values.contains(cur) {
                subStatusSelection = cur
                subStatusOtherText = ""
            } else if !cur.isEmpty {
                subStatusSelection = "other"
                subStatusOtherText = cur
            } else {
                subStatusSelection = opts.first?.value ?? ""
                subStatusOtherText = ""
            }
        }

        // Overview and tags
        refreshOverviewState()
        loadOverviewIfNeeded()
        app.refreshAllTagsIfNeeded(for: projectDir.deletingLastPathComponent())

        // Dates
        seedCreatedUpdatedDates()

        // Domain tags
        refreshDomainTags()
    }

    // MARK: - Overview helpers
    private var overviewURL: URL { projectDir.appendingPathComponent("overview.md") }
    private var projectJSONURL: URL { projectDir.appendingPathComponent("_project.json") }

    private func refreshOverviewState() {
        overviewExists = FileManager.default.fileExists(atPath: overviewURL.path)
    }

    private func loadOverviewIfNeeded() {
        guard overviewExists else { return }
        if let data = try? Data(contentsOf: overviewURL), let text = String(data: data, encoding: .utf8) {
            overviewText = text
        } else {
            overviewText = ""
        }
    }

    private func openOverview() {
        loadOverviewIfNeeded()
        showOverviewEditor = true
    }

    private func createOverview() {
        let accessed = projectDir.startAccessingSecurityScopedResource()
        defer { if accessed { projectDir.stopAccessingSecurityScopedResource() } }
        do {
            if !FileManager.default.fileExists(atPath: overviewURL.path) {
                try "".data(using: .utf8)?.write(to: overviewURL, options: .atomic)
            }
            refreshOverviewState()
            openOverview()
        } catch {
            #if DEBUG
            print("Failed to create overview.md at \(overviewURL): \(error)")
            #endif
        }
    }

    private func openProjectJSON() {
        jsonViewerText = ""
        isLoadingJSON = true
        showJSONViewer = true

        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let accessed = projectDir.startAccessingSecurityScopedResource()
            defer { if accessed { projectDir.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: projectJSONURL)
                var value: String
                if let pretty = prettyPrintedJSON(from: data) {
                    value = pretty
                } else if let raw = String(data: data, encoding: .utf8) {
                    value = raw
                } else {
                    value = "(Unable to decode JSON as UTF-8)"
                }
                DispatchQueue.main.async {
                    self.jsonViewerText = value
                    self.isLoadingJSON = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.jsonViewerText = "Error loading _project.json: \(error.localizedDescription)"
                    self.isLoadingJSON = false
                }
                #if DEBUG
                print("Failed to open _project.json at \(projectJSONURL): \(error)")
                #endif
            }
        }
    }

    private func saveOverview(_ text: String) {
        isSavingOverview = true
        let url = overviewURL
        let accessed = projectDir.startAccessingSecurityScopedResource()

        defer {
            if accessed { projectDir.stopAccessingSecurityScopedResource() }
            isSavingOverview = false
        }

        do {
            if !FileManager.default.fileExists(atPath: url.deletingLastPathComponent().path) {
                try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            }
            if let data = text.data(using: .utf8) {
                try data.write(to: url, options: .atomic)
            }
            overviewText = text
            refreshOverviewState()
        } catch {
            #if DEBUG
            print("Failed to save overview.md at \(url): \(error)")
            #endif
        }
    }

    private func prettyPrintedJSON(from data: Data) -> String? {
        do {
            let obj = try JSONSerialization.jsonObject(with: data, options: [])
            let prettyData = try JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys])
            return String(data: prettyData, encoding: .utf8)
        } catch {
            return nil
        }
    }

    private func limitedToThreeSentences(_ text: String) -> String {
        let separators = CharacterSet(charactersIn: ".!?")
        var sentences: [String] = []
        var current = ""
        for ch in text {
            current.append(ch)
            if String(ch).rangeOfCharacter(from: separators) != nil {
                let s = current.trimmingCharacters(in: .whitespacesAndNewlines)
                if !s.isEmpty { sentences.append(s) }
                current = ""
                if sentences.count >= 3 { break }
            }
        }
        if sentences.count < 3 {
            let tail = current.trimmingCharacters(in: .whitespacesAndNewlines)
            if !tail.isEmpty { sentences.append(tail) }
        }
        return sentences.prefix(3).joined(separator: " ")
    }

    private func addTag() {
        let t = newTagText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return }
        if !wiz.project.tags.contains(t) { wiz.project.tags.append(t) }
        app.registerTag(t)
        newTagText = ""
    }

    private func refreshDomainTags() {
        domainTags = []
        let domainURL = projectDir.deletingLastPathComponent()
        let accessed = domainURL.startAccessingSecurityScopedResource()
        defer { if accessed { domainURL.stopAccessingSecurityScopedResource() } }

        var tags = Set<String>()
        let fm = FileManager.default
        if let enumerator = fm.enumerator(at: domainURL, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let url as URL in enumerator where url.lastPathComponent == "_project.json" {
                if let data = try? Data(contentsOf: url),
                   let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let arr = obj["tags"] as? [String] {
                    for t in arr { tags.insert(t) }
                }
            }
        }
        domainTags = tags
    }

    private func seedCreatedUpdatedDates() {
        // Determine createdAtEditable and initial values for createdAtDraft and updatedAtDraft
        if wiz.project.reviewed == .bool(false) {
            // If reviewed false, editable and load from file dates if available, else from project
            createdAtEditable = true

            // Try load file dates from file system for created and updated date
            let accessed = projectDir.startAccessingSecurityScopedResource()
            defer { if accessed { projectDir.stopAccessingSecurityScopedResource() } }
            let fileManager = FileManager.default
            let path = projectDir.path
            var createdDate: Date? = nil
            var modifiedDate: Date? = nil
            do {
                let attr = try fileManager.attributesOfItem(atPath: path)
                createdDate = attr[.creationDate] as? Date
                modifiedDate = attr[.modificationDate] as? Date
            } catch {
                #if DEBUG
                print("Failed to read file attributes for \(path): \(error)")
                #endif
            }
            createdAtDraft = createdDate ?? wiz.project.createdAt
            updatedAtDraft = modifiedDate ?? wiz.project.updatedAt

            // Also reflect to model here if needed
            wiz.project.createdAt = createdAtDraft
            wiz.project.updatedAt = updatedAtDraft
        } else {
            // reviewed != false
            createdAtEditable = false
            // Use project values directly
            createdAtDraft = wiz.project.createdAt
            updatedAtDraft = wiz.project.updatedAt
        }
    }

    private struct WrapHStack<Content: View>: View {
        let spacing: CGFloat
        let content: () -> Content

        init(spacing: CGFloat = 6, @ViewBuilder content: @escaping () -> Content) {
            self.spacing = spacing
            self.content = content
        }

        var body: some View {
            FlowLayout(spacing: spacing) { content() }
        }
    }
}

struct MultiPickerInline: View {
    let title: String
    let all: [String]
    @Binding var selection: Set<String>
    private let columns: [GridItem] = [GridItem(.flexible(minimum: 120)), GridItem(.flexible(minimum: 120))]
    var body: some View {
        GroupBox(title) {
            LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                ForEach(all, id: \.self) { item in
                    Toggle(item, isOn: Binding(
                        get: { selection.contains(item) },
                        set: { newValue in if newValue { selection.insert(item) } else { selection.remove(item) } }
                    ))
                    .toggleStyle(.checkbox)
                }
            }
            .padding(6)
        }
    }
}

struct FlowLayout: View {
    let spacing: CGFloat
    let content: () -> AnyView
    init<Content: View>(spacing: CGFloat = 6, @ViewBuilder content: @escaping () -> Content) {
        self.spacing = spacing
        self.content = { AnyView(content()) }
    }
    var body: some View {
        _FlowLayout(spacing: spacing) { content() }
    }
}

private struct _FlowLayout: Layout {
    let spacing: CGFloat
    init(spacing: CGFloat = 6) { self.spacing = spacing }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        // Determine an effective max width that is always finite
        let proposedWidth = proposal.width
        let hasFiniteProposedWidth = proposedWidth.map { $0.isFinite } ?? false
        let maxLineWidth = hasFiniteProposedWidth ? proposedWidth! : CGFloat.greatestFiniteMagnitude

        var currentLineWidth: CGFloat = 0
        var usedWidth: CGFloat = 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            // If this item would overflow the line, wrap
            if currentLineWidth > 0 && currentLineWidth + sz.width > maxLineWidth {
                usedWidth = max(usedWidth, currentLineWidth - spacing)
                totalHeight += rowHeight + spacing
                currentLineWidth = 0
                rowHeight = 0
            }
            currentLineWidth += sz.width + spacing
            rowHeight = max(rowHeight, sz.height)
        }

        // Finalize the last line
        if currentLineWidth > 0 {
            usedWidth = max(usedWidth, currentLineWidth - spacing)
            totalHeight += rowHeight
        } else if totalHeight == 0 {
            // No subviews case
            usedWidth = 0
            totalHeight = 0
        }

        // Return a finite width. If proposal width was finite, honor it; otherwise use the used width.
        let returnWidth: CGFloat
        if let w = proposal.width, w.isFinite {
            returnWidth = w
        } else {
            returnWidth = usedWidth
        }

        return CGSize(width: max(0, returnWidth), height: max(0, totalHeight))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // Use a finite line width for placement
        let availableWidth: CGFloat
        if bounds.width.isFinite && bounds.width > 0 {
            availableWidth = bounds.width
        } else if let w = proposal.width, w.isFinite, w > 0 {
            availableWidth = w
        } else {
            // Fallback to a large finite width if nothing else is available
            availableWidth = 10_000
        }

        var x: CGFloat = bounds.minX
        var y: CGFloat = bounds.minY
        var rowHeight: CGFloat = 0

        for s in subviews {
            let sz = s.sizeThatFits(.unspecified)
            if (x - bounds.minX) > 0 && (x - bounds.minX) + sz.width > availableWidth {
                // Wrap to next line
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }

            s.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: sz.width, height: sz.height))
            x += sz.width + spacing
            rowHeight = max(rowHeight, sz.height)
        }
    }
}

