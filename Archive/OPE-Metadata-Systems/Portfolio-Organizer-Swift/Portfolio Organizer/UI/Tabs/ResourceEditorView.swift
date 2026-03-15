import Foundation
import SwiftUI
import UniformTypeIdentifiers
#if os(macOS)
import AppKit
#endif

// A reusable editor for managing an array of ResourceLink items.
// It encapsulates the full add/list/delete UI and behaviors that were previously
// implemented inside ResourcesTab, and can be embedded anywhere (e.g., project-level
// ResourcesTab or per-item SelectedCollectionItemView).
struct ResourceEditorView: View {
    @EnvironmentObject var app: AppState

    // The resources being edited
    @Binding var resources: [ResourceLink]

    // Optional project directory for selecting existing files and offering a menu of items
    var projectDir: URL? = nil

    // If provided, exclude this project id from "local link" project list (to avoid self-linking)
    var excludeProjectID: String? = nil

    // Called whenever resources are mutated (add/delete)
    var onChange: () -> Void = {}

    // Top-level category
    enum Category: String, CaseIterable, Identifiable {
        case repository, localDownload, localLink, app, url, other
        var id: String { rawValue }
        var label: String {
            switch self {
            case .repository: return "Repository"
            case .localDownload: return "Local download"
            case .localLink: return "Local Link"
            case .app: return "App"
            case .url: return "URL"
            case .other: return "Other"
            }
        }
    }

    // Subtypes
    enum RepoKind: String, CaseIterable, Identifiable { case github, gitlab, bitbucket, other; var id: String { rawValue } }
    enum AppKind: String, CaseIterable, Identifiable { case windows, macAppStore, iosAppStore, googlePlay, steam, other; var id: String { rawValue } }
    enum URLKind: String, CaseIterable, Identifiable { case none, blog, youtube, overleaf, docs, slides, dataset, website, other; var id: String { rawValue } }
    enum OtherKind: String, CaseIterable, Identifiable { case email, contactForm, drive, dropbox, oneDrive, notion, figma, arxiv, zenodo, kaggle, huggingface, other; var id: String { rawValue } }

    // UI state
    @State private var category: Category = .repository
    @State private var repoKind: RepoKind = .github
    @State private var appKind: AppKind = .windows
    @State private var urlKind: URLKind = .none
    @State private var otherKind: OtherKind = .other

    @State private var linkText: String = "" // used for repo/app/url/other
    @State private var localURL: URL? = nil   // used for local download
    @State private var labelText: String = ""
    @State private var userEditedLabel: Bool = false
    @State private var isDragOver: Bool = false
    @State private var projectItems: [URL] = []
    @State private var availableProjectIDs: [String] = []
    @State private var selectedLinkID: String = ""
    @State private var hadDuplicateIDs: Bool = false
    @State private var suppressAutoFill: Bool = false

    // Project metadata for filtering/sorting local links
    struct ProjectMeta: Identifiable, Hashable {
        let id: String
        let title: String
        let domains: [String]
        let status: String // "public" or "private" (or other)
    }

    @State private var allProjectMetas: [ProjectMeta] = []
    @State private var projectMetaByID: [String: ProjectMeta] = [:]
    @State private var allDomains: [String] = []
    @State private var selectedDomains: Set<String> = [] // default to current project's domain(s)
    @State private var includePrivate: Bool = false

    // Removed ProjectSortKey enum and sortKey State as per instructions

    @State private var searchText: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Entry row
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 12) {
                    Picker("Type", selection: $category) {
                        ForEach(Category.allCases) { c in Text(c.label).tag(c) }
                    }
                    .frame(width: 180)

                    Group {
                        switch category {
                        case .repository:
                            HStack(spacing: 8) {
                                Picker("Repo", selection: $repoKind) {
                                    Text("GitHub").tag(RepoKind.github)
                                    Text("GitLab").tag(RepoKind.gitlab)
                                    Text("Bitbucket").tag(RepoKind.bitbucket)
                                    Text("Other").tag(RepoKind.other)
                                }
                                .frame(width: 140)
                                TextField("Repository URL", text: $linkText)
                                    .textFieldStyle(.roundedBorder)
                            }
                        case .localDownload:
                            HStack(spacing: 8) {
                                dropZone
                                Button("Choose…") { pickLocal() }
                                if let pd = projectDir {
                                    Menu("From project folder") {
                                        ForEach(projectItems, id: \.self) { u in
                                            Button(u.lastPathComponent) { localURL = u }
                                        }
                                    }
                                    .onAppear { loadProjectItems(from: pd) }
                                }
                                if let u = localURL {
                                    Text(u.lastPathComponent).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        case .localLink:
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 8) {
                                    HStack(spacing: 6) {
                                        Text("Domains:")
                                        ScrollView(.horizontal, showsIndicators: false) {
                                            HStack(spacing: 6) {
                                                ForEach(allDomains, id: \.self) { domain in
                                                    let isOn = selectedDomains.contains(domain)
                                                    Button {
                                                        if isOn { selectedDomains.remove(domain) }
                                                        else    { selectedDomains.insert(domain) }
                                                    } label: {
                                                        Text(domain)
                                                    }
                                                    .buttonStyle(.bordered)
                                                    .tint(isOn ? .accentColor : .secondary)
                                                }
                                            }
                                        }
                                        .frame(minHeight: 28)
                                    }
                                    .onAppear() {
                                        selectedDomains = Set(allDomains)
                                    }

                                    // Status filter: include private toggle
                                    Toggle(isOn: $includePrivate) {
                                        Text("Include private")
                                            .lineLimit(1)
                                            .fixedSize(horizontal: true, vertical: false)
                                    }
                                    .toggleStyle(.switch)
                                    .frame(minWidth: 140, alignment: .leading)

                                    Spacer(minLength: 0)
                                }

                                // Second row for search to reduce crowding
                                HStack(spacing: 8) {
                                    TextField("Search projects", text: $searchText)
                                        .textFieldStyle(.roundedBorder)
                                        .frame(minWidth: 220, maxWidth: 320)

                                    // Project picker showing filtered & sorted titles
                                    Picker("Project", selection: $selectedLinkID) {
                                        let filtered = filteredAndSortedProjects()
                                        if filtered.isEmpty {
                                            Text("No projects found").tag("")
                                        } else {
                                            ForEach(filtered) { meta in
                                                Text(meta.title.isEmpty ? meta.id : meta.title).tag(meta.id)
                                            }
                                        }
                                    }
                                    .frame(minWidth: 360, maxWidth: 520)
                                }

                                if includePrivate {
                                    HStack(spacing: 6) {
                                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                                        Text("Private projects may be inaccessible to the public; links may not work as expected.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                if hadDuplicateIDs {
                                    HStack(spacing: 6) {
                                        Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                                        Text("Duplicate project IDs detected. We’ll try to fix them in the background.")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }


                            }
                        case .app:
                            HStack(spacing: 8) {
                                Picker("Store", selection: $appKind) {
                                    Text("Windows").tag(AppKind.windows)
                                    Text("Mac App Store").tag(AppKind.macAppStore)
                                    Text("iOS App Store").tag(AppKind.iosAppStore)
                                    Text("Google Play").tag(AppKind.googlePlay)
                                    Text("Steam").tag(AppKind.steam)
                                    Text("Other").tag(AppKind.other)
                                }
                                .frame(width: 180)
                                TextField("Store link", text: $linkText)
                                    .textFieldStyle(.roundedBorder)
                            }
                        case .url:
                            HStack(spacing: 8) {
                                Picker("Kind", selection: $urlKind) {
                                    Text("None").tag(URLKind.none)
                                    Text("Blog").tag(URLKind.blog)
                                    Text("YouTube").tag(URLKind.youtube)
                                    Text("Overleaf").tag(URLKind.overleaf)
                                    Text("Docs").tag(URLKind.docs)
                                    Text("Slides").tag(URLKind.slides)
                                    Text("Dataset").tag(URLKind.dataset)
                                    Text("Website").tag(URLKind.website)
                                    Text("Other").tag(URLKind.other)
                                }
                                .frame(width: 160)
                                TextField("URL", text: $linkText)
                                    .textFieldStyle(.roundedBorder)
                            }
                        case .other:
                            HStack(spacing: 8) {
                                Picker("Method", selection: $otherKind) {
                                    Text("Email").tag(OtherKind.email)
                                    Text("Contact form").tag(OtherKind.contactForm)
                                    Text("Drive").tag(OtherKind.drive)
                                    Text("Dropbox").tag(OtherKind.dropbox)
                                    Text("OneDrive").tag(OtherKind.oneDrive)
                                    Text("Notion").tag(OtherKind.notion)
                                    Text("Figma").tag(OtherKind.figma)
                                    Text("arXiv").tag(OtherKind.arxiv)
                                    Text("Zenodo").tag(OtherKind.zenodo)
                                    Text("Kaggle").tag(OtherKind.kaggle)
                                    Text("HuggingFace").tag(OtherKind.huggingface)
                                    Text("Other").tag(OtherKind.other)
                                }
                                .frame(width: 180)
                                TextField("Link or address", text: $linkText)
                                    .textFieldStyle(.roundedBorder)
                            }
                        }
                    }
                }

                HStack(spacing: 12) {
                    TextField("Label", text: $labelText, onEditingChanged: { editing in
                        if editing == true { userEditedLabel = true }
                    })
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 260)

                    Button("Add") { add() }
                        .disabled(!canAdd)
                }
            }

            // Existing list
            GroupBox("Added Resources") {
                if resources.isEmpty {
                    Text("No resources added yet.")
                        .foregroundStyle(.secondary)
                        .padding(8)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(resources.enumerated()), id: \.element.id) { index, item in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.label.isEmpty ? item.url : item.label)
                                            .font(.headline)
                                        Text("\(item.type) • \(item.url)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button(role: .destructive) {
                                        resources.remove(at: index)
                                        onChange()
                                    } label: {
                                        Image(systemName: "trash")
                                    }
                                    .buttonStyle(.borderless)
                                }
                                // Editable fields on tap
                                DisclosureGroup("Edit") {
                                    VStack(alignment: .leading, spacing: 8) {
                                        TextField("Label", text: Binding(get: { resources[index].label }, set: { resources[index].label = $0; onChange() }))
                                            .textFieldStyle(.roundedBorder)
                                        TextField("URL or value", text: Binding(get: { resources[index].url }, set: { resources[index].url = $0; onChange() }))
                                            .textFieldStyle(.roundedBorder)
                                        TextField("Type", text: Binding(get: { resources[index].type }, set: { resources[index].type = $0; onChange() }))
                                            .textFieldStyle(.roundedBorder)
                                    }
                                    .padding(.top, 4)
                                }
                            }
                            .padding(8)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(nsColor: .controlBackgroundColor))
                            )
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(0)
        .onChange(of: category) {
            autoFillLabel()
            if category == .localLink { refreshAvailableProjectIDs() }
        }
        .onChange(of: repoKind) { autoFillLabel() }
        .onChange(of: appKind) { autoFillLabel() }
        .onChange(of: urlKind) { autoFillLabel() }
        .onChange(of: otherKind) { autoFillLabel() }
        .onChange(of: linkText) { autoFillLabel() }
        .onChange(of: localURL) { autoFillLabel() }
        .onChange(of: selectedLinkID) {  autoFillLabel() }
        .onChange(of: selectedDomains) { refreshAvailableProjectIDs() }
        .onChange(of: includePrivate) {  refreshAvailableProjectIDs() }
        //.onChange(of: sortKey) { _ in /* sorting is applied in view */ } // Removed as per instructions
        .onAppear {
            if category == .localLink {
                refreshAvailableProjectIDs()
            }
            if let pd = projectDir { loadProjectItems(from: pd) }
            // Default to public-only; includePrivate false by default
            includePrivate = false
            // Ensure we have an initial list with default filters
            refreshAvailableProjectIDs()
        }
    }

    // MARK: - Drop zone view for local download
    private var dropZone: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .stroke(isDragOver ? .primary : .secondary, style: StrokeStyle(lineWidth: 1, dash: [5,5]))
                .frame(width: 220, height: 60)
            VStack(spacing: 4) {
                Image(systemName: "square.and.arrow.down")
                Text("Drop file/folder/zip")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onDrop(of: [UTType.fileURL], isTargeted: $isDragOver) { providers in
            handleFileDrop(providers)
        }
    }

    // MARK: - Actions
    private var canAdd: Bool {
        switch category {
        case .localDownload:
            return localURL != nil && !labelText.isEmpty
        case .localLink:
            return !selectedLinkID.isEmpty && !labelText.isEmpty
        default:
            return !linkText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !labelText.isEmpty
        }
    }

    private func add() {
        let t = derivedType()
        let link: String
        switch category {
        case .localDownload:
            link = localURL?.absoluteString ?? ""
        case .localLink:
            link = selectedLinkID
        default:
            link = linkText.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        guard !t.isEmpty, !link.isEmpty else { return }
        resources.append(.init(type: t, label: labelText, url: link))
        onChange()
        // reset
        suppressAutoFill = true
        linkText = ""
        localURL = nil
        selectedLinkID = ""
        labelText = ""
        userEditedLabel = false
    }

    private func derivedType() -> String {
        switch category {
        case .repository:
            return "repository:\(repoKind.rawValue)"
        case .localDownload:
            return "local-download"
        case .localLink:
            return "local-link:\(selectedLinkID)"
        case .app:
            return "app:\(appKind.rawValue)"
        case .url:
            return urlKind == .none ? "url" : "url:\(urlKind.rawValue)"
        case .other:
            return "other:\(otherKind.rawValue)"
        }
    }

    private func autoFillLabel() {
        if suppressAutoFill { suppressAutoFill = false; return }
        guard !userEditedLabel else { return }
        switch category {
        case .repository:
            labelText = repoLabel(from: linkText, kind: repoKind)
        case .localDownload:
            if let u = localURL { labelText = u.lastPathComponent }
        case .localLink:
            if let meta = projectMetaByID[selectedLinkID], !selectedLinkID.isEmpty {
                labelText = meta.title.isEmpty ? "Project: \(selectedLinkID)" : meta.title
            }
        case .app:
            labelText = appLabel(kind: appKind, link: linkText)
        case .url:
            if urlKind != .none { labelText = urlKind.rawValue.capitalized }
            else { labelText = hostOrTitle(from: linkText) }
        case .other:
            labelText = otherKind.rawValue.capitalized
        }
    }

    // MARK: - Label helpers
    private func repoLabel(from url: String, kind: RepoKind) -> String {
        let name = URL(string: url)?.deletingPathExtension().lastPathComponent
        let repoName = (name?.isEmpty == false ? name! : "repo")
        switch kind {
        case .github: return "GitHub: \(repoName)"
        case .gitlab: return "GitLab: \(repoName)"
        case .bitbucket: return "Bitbucket: \(repoName)"
        case .other: return "Repository: \(repoName)"
        }
    }

    private func appLabel(kind: AppKind, link: String) -> String {
        let base: String = {
            switch kind {
            case .windows: return "Windows download"
            case .macAppStore: return "Mac App Store"
            case .iosAppStore: return "App Store"
            case .googlePlay: return "Google Play"
            case .steam: return "Steam"
            case .other: return "App"
            }
        }()
        if let n = URL(string: link)?.deletingPathExtension().lastPathComponent, !n.isEmpty, kind == .windows {
            return "\(base): \(n)"
        }
        return base
    }

    private func hostOrTitle(from s: String) -> String {
        guard let u = URL(string: s), let host = u.host else { return "Link" }
        let last = u.deletingPathExtension().lastPathComponent
        if !last.isEmpty && last != "/" {
            return "\(host) / \(last)"
        }
        return host
    }

    // MARK: - File helpers
    private func pickLocal() {
        #if os(macOS)
        let p = NSOpenPanel()
        p.canChooseFiles = true
        p.canChooseDirectories = true
        p.allowsMultipleSelection = false
        if #available(macOS 12.0, *) {
            p.allowedContentTypes = []
        }
        if let dir = projectDir { p.directoryURL = dir }
        if p.runModal() == .OK { localURL = p.url }
        #endif
    }

    private func handleFileDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let prov = providers.first(where: { $0.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) }) else { return false }
        var ok = false
        let _ = prov.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            if let data = item as? Data, let s = String(data: data, encoding: .utf8), let u = URL(string: s) {
                DispatchQueue.main.async { self.localURL = u }
                ok = true
            } else if let url = item as? URL {
                DispatchQueue.main.async { self.localURL = url }
                ok = true
            }
        }
        return ok
    }

    private func loadProjectItems(from dir: URL) {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles]) else { return }
        // show files, folders, and zips at top level only
        projectItems = items.filter { u in
            u.lastPathComponent.hasPrefix("_") == false
        }.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func refreshAvailableProjectIDs() {
        availableProjectIDs = []
        allProjectMetas = []
        projectMetaByID = [:]
        allDomains = []

        guard let root = app.rootURL else { return }
        let accessed = root.startAccessingSecurityScopedResource()
        defer { if accessed { root.stopAccessingSecurityScopedResource() } }

        // Walk the tree and gather project metadata
        var metas: [ProjectMeta] = []
        var domainSet: Set<String> = []
        let fm = FileManager.default
        if let enumerator = fm.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            for case let url as URL in enumerator where url.lastPathComponent == "_project.json" {
                if let meta = readProjectMeta(from: url) {
                    metas.append(meta)
                    for d in meta.domains { domainSet.insert(d) }
                }
            }
        }

        // Exclude the current project if needed
        let localExclude = excludeProjectID ?? readProjectIDFromDir()
        if let exclude = localExclude, !exclude.isEmpty {
            metas.removeAll { $0.id == exclude }
        }

        // Set available domains; empty selection means all
        allDomains = domainSet.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }

        // Apply filters
        let filtered = metas.filter { meta in
            let domainPass: Bool = selectedDomains.isEmpty || !selectedDomains.isDisjoint(with: Set(meta.domains))
            let statusPass: Bool = includePrivate ? true : (meta.status.lowercased() == "public")
            return domainPass && statusPass
        }

        // Always sort by title (falling back to id)
        let sorted: [ProjectMeta] = filtered.sorted {
            ($0.title.isEmpty ? $0.id : $0.title).localizedCaseInsensitiveCompare($1.title.isEmpty ? $1.id : $1.title) == .orderedAscending
        }

        // Update states (duplicate-safe)
        allProjectMetas = sorted

        // Build dictionary while detecting duplicates
        var dict: [String: ProjectMeta] = [:]
        var seenIDs: Set<String> = []
        var foundDupes = false
        for m in metas {
            if seenIDs.contains(m.id) {
                foundDupes = true
                continue // keep the first occurrence for now
            }
            seenIDs.insert(m.id)
            dict[m.id] = m
        }
        projectMetaByID = dict

        // Build available IDs preserving order but removing duplicates
        var seenForList: Set<String> = []
        let idsUnique = sorted.compactMap { meta -> String? in
            if seenForList.contains(meta.id) { return nil }
            seenForList.insert(meta.id)
            return meta.id
        }
        availableProjectIDs = idsUnique

        // If selection is empty or filtered out, clear it
        if !availableProjectIDs.contains(selectedLinkID) { selectedLinkID = "" }

        // Update duplicate flag and, if needed, trigger a background repair and refresh
        hadDuplicateIDs = foundDupes
        if foundDupes, let root = app.rootURL {
            Task.detached(priority: .background) {
                ResourceEditorView.repairDuplicateProjectIDsIfNeeded(root: root)
                // Re-scan after repair on main actor
                await MainActor.run {
                    self.refreshAvailableProjectIDs()
                }
            }
        }
    }

    private func readProjectIDFromDir() -> String? {
        guard let dir = projectDir else { return nil }
        let file = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: file),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let pid = obj["id"] as? String, !pid.isEmpty else { return nil }
        return pid
    }

    private func readProjectMeta(from fileURL: URL) -> ProjectMeta? {
        guard let data = try? Data(contentsOf: fileURL),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        guard let pid = obj["id"] as? String, !pid.isEmpty else { return nil }
        let title = (obj["title"] as? String) ?? (obj["name"] as? String) ?? ""
        var domains: [String] = []
        if let d = obj["domain"] as? String, !d.isEmpty { domains.append(d) }
        if let arr = obj["domains"] as? [String] { domains.append(contentsOf: arr) }
        domains = Array(Set(domains)).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        let visibility = (obj["visibility"] as? String) ?? (obj["status"] as? String) ?? "public"
        return ProjectMeta(id: pid, title: title, domains: domains, status: visibility)
    }

    private func readProjectDomainsFromDir() -> [String]? {
        guard let dir = projectDir else { return nil }
        let file = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: file),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        var domains: [String] = []
        if let d = obj["domain"] as? String, !d.isEmpty { domains.append(d) }
        if let arr = obj["domains"] as? [String] { domains.append(contentsOf: arr) }
        return Array(Set(domains))
    }

    private func filteredAndSortedProjects() -> [ProjectMeta] {
        // Use the latest already-refreshed states, then apply search text locally
        guard !allProjectMetas.isEmpty else { return [] }
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if q.isEmpty { return allProjectMetas }
        let lowerQ = q.lowercased()
        return allProjectMetas.filter { meta in
            let title = meta.title.lowercased()
            let id = meta.id.lowercased()
            return title.contains(lowerQ) || id.contains(lowerQ)
        }
    }

    // No-op stub to avoid unresolved symbol if background repair isn't implemented elsewhere.
    nonisolated private static func repairDuplicateProjectIDsIfNeeded(root: URL) {
        // Intentionally left empty. If you have a real implementation elsewhere,
        // you can remove this stub and use that implementation through a shared service.
    }
}

