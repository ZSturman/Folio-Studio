import Foundation
import SwiftUI
import AppKit
import UniformTypeIdentifiers
#if os(macOS)
import QuickLookThumbnailing
#endif

struct CollectionFolderEditorView: View {
    @EnvironmentObject var app: AppState
    @ObservedObject var wiz: WizardCoordinator
    //let config: Config
    let projectDir: URL

    // Navigation and view mode like FolderPreviewView
    @State private var currentURL: URL? = nil
    private enum ViewMode: String, CaseIterable, Identifiable { case list, grid; var id: String { rawValue } }
    @State private var viewMode: ViewMode = .list

    // Selection and per-item state like CollectionItemsTab
    @State private var allCollectionFiles: [URL] = []
    @State private var includedRelativePaths: Set<String> = []
    @State private var collectionLabels: [String: String] = [:]
    @State private var collectionSummaries: [String: String] = [:]
    @State private var collectionThumbnails: [String: String] = [:]
    @State private var collectionItemIDs: [String: String] = [:]
    @State private var collectionItemResources: [String: [ResourceLink]] = [:]

    // Tree data for list mode
    struct Node: Identifiable { let url: URL; let isDir: Bool; var children: [Node]?; var id: String { url.path } }
    @State private var tree: [Node] = []

    // Sorting (simple by name)
    enum SortOption: String, CaseIterable, Identifiable { case name, type; var id: String { rawValue }; var title: String { self == .name ? "Name" : "Type" } }
    @State private var sortOption: SortOption = .name
    @State private var sortAscending: Bool = true
    @State private var showIncompatible: Bool = false


    // MARK: - Allowed types and helpers copied from CollectionItemsTab
    private let allowedCollectionExtensions: Set<String> = [
        "zip","tar","gz","tgz","bz2","7z",
        "pdf","pptx","ppt","ppsx","docx","doc",
        "xlsx","xls","csv",
        "png","jpg","jpeg","gif",
        "txt","md",
        "mp3","mp4","avi","mov",
        "html","htm",
        "glb"
    ]

    private func isAllowedCollectionFile(_ url: URL) -> Bool {
        guard !isDirectory(url) else { return false }
        let ext = url.pathExtension.lowercased()
        return allowedCollectionExtensions.contains(ext)
    }

    private func isDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        return isDir.boolValue
    }

    private func relativePath(of url: URL, to base: URL) -> String {
        var baseWithSlash = base.absoluteURL
        if !baseWithSlash.path.hasSuffix("/") { baseWithSlash.appendPathComponent("") }
        return url.path.replacingOccurrences(of: baseWithSlash.path, with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    private func inferCollectionType(for url: URL) -> String {
        let ext = url.pathExtension.lowercased()
        return allowedCollectionExtensions.contains(ext) ? ext : "file"
    }

    private func slugify(_ input: String) -> String {
        let lowered = input.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = lowered.replacingOccurrences(of: "[^\\w\\s-]+", with: "", options: .regularExpression)
        let collapsed = allowed.replacingOccurrences(of: "[\\s-/]+", with: "_", options: .regularExpression)
        let trimmed = collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        return trimmed.isEmpty ? "untitled" : trimmed
    }

    private func resourceID(for relPath: String) -> String { slugify(relPath) }

    private func defaultLabel(for relPath: String) -> String {
        URL(fileURLWithPath: relPath).deletingPathExtension().lastPathComponent
    }

    private func thumbnailsFolderURL(for base: URL) -> URL { base.appendingPathComponent("_collection_thumbnails", isDirectory: true) }

    private func ensureThumbnailsFolderExists(at url: URL) {
        if !FileManager.default.fileExists(atPath: url.path) { try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true) }
    }

    private func isImageFileURL(_ url: URL) -> Bool { ["png","jpg","jpeg","gif","heic","tiff","bmp","webp"].contains(url.pathExtension.lowercased()) }

    private func thumbnailFileName(for relPath: String, selectedExt: String? = nil) -> String {
        let rid = collectionItemIDs[relPath] ?? resourceID(for: relPath)
        let ext = (selectedExt?.isEmpty == false ? selectedExt! : projectDir.appendingPathComponent(relPath).pathExtension)
        let cleanExt = ext.isEmpty ? "png" : ext
        return "\(rid)_thumbnail.\(cleanExt)"
    }

    private func ensureDefaultThumbnailIfNeeded(for relPath: String) {
        guard collectionThumbnails[relPath] == nil || collectionThumbnails[relPath]?.isEmpty == true else { return }
        let fullURL = projectDir.appendingPathComponent(relPath)
        guard isImageFileURL(fullURL) else { return }
        if collectionItemIDs[relPath] == nil { collectionItemIDs[relPath] = resourceID(for: relPath) }
        let thumbsDir = thumbnailsFolderURL(for: projectDir)
        ensureThumbnailsFolderExists(at: thumbsDir)
        let destName = thumbnailFileName(for: relPath)
        let destURL = thumbsDir.appendingPathComponent(destName)
        do {
            if FileManager.default.fileExists(atPath: destURL.path) { try? FileManager.default.removeItem(at: destURL) }
            try FileManager.default.copyItem(at: fullURL, to: destURL)
            let relThumb = relativePath(of: destURL, to: projectDir)
            collectionThumbnails[relPath] = relThumb
        } catch { }
    }

    private func chooseThumbnail(for rel: String) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = "Select a thumbnail image"
        panel.directoryURL = projectDir
        if panel.runModal() == .OK, let selected = panel.url {
            let thumbsDir = thumbnailsFolderURL(for: projectDir)
            ensureThumbnailsFolderExists(at: thumbsDir)
            if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
            let ext = selected.pathExtension.isEmpty ? "png" : selected.pathExtension
            let fileName = thumbnailFileName(for: rel, selectedExt: ext)
            let destURL = thumbsDir.appendingPathComponent(fileName)
            do {
                if FileManager.default.fileExists(atPath: destURL.path) { try? FileManager.default.removeItem(at: destURL) }
                try FileManager.default.copyItem(at: selected, to: destURL)
                let relPath = relativePath(of: destURL, to: projectDir)
                collectionThumbnails[rel] = relPath
                persistToJSON()
            } catch { }
        }
    }

    // MARK: - JSON seed/persist (copied/adapted)
    private func scanAllFilesUnder(_ base: URL) -> [URL] {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: base, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) else { return [] }
        var results: [URL] = []
        for case let url as URL in enumerator {
            let name = url.lastPathComponent
            if name.hasPrefix("_") { continue }
            var isDir: ObjCBool = false
            FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
            if isDir.boolValue { continue }
            results.append(url)
        }
        return results.sorted(by: { $0.path < $1.path })
    }

    private func seedFromJSON() {
        let projectJSONURL = projectDir.appendingPathComponent("_project.json")
        var jsonObj: [String: Any] = [:]
        if let data = try? Data(contentsOf: projectJSONURL), let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            jsonObj = obj
        }
        allCollectionFiles = scanAllFilesUnder(projectDir)
        var includedPaths: Set<String> = []
        var labels: [String: String] = [:]
        var summaries: [String: String] = [:]
        var thumbnails: [String: String] = [:]
        var itemResources: [String: [ResourceLink]] = [:]
        var ids: [String: String] = [:]
        if let collection = jsonObj["collection"] as? [String: Any], let items = collection["items"] as? [[String: Any]] {
            for it in items {
                guard let path = it["path"] as? String else { continue }
                let fullURL = projectDir.appendingPathComponent(path)
                if isAllowedCollectionFile(fullURL) {
                    includedPaths.insert(path)
                    if let label = it["label"] as? String { labels[path] = label }
                    if let summary = it["summary"] as? String { summaries[path] = summary }
                    if let thumb = it["thumbnail"] as? String { thumbnails[path] = thumb }
                    if let resArr = it["resources"] as? [[String: Any]] {
                        var resLinks: [ResourceLink] = []
                        for res in resArr {
                            if let type = res["type"] as? String, let url = res["url"] as? String {
                                let label = res["label"] as? String ?? ""
                                resLinks.append(ResourceLink(type: type, label: label, url: url))
                            }
                        }
                        if !resLinks.isEmpty { itemResources[path] = resLinks }
                    }
                    if let rid = it["id"] as? String, !rid.isEmpty { ids[path] = rid }
                }
            }
        }
        let allowedPathsSet = Set(allCollectionFiles.map { relativePath(of: $0, to: projectDir) })
        includedRelativePaths = includedPaths.intersection(allowedPathsSet)
        collectionLabels = labels
        collectionSummaries = summaries
        collectionThumbnails = thumbnails
        collectionItemResources = itemResources
        for rel in includedRelativePaths { if ids[rel] == nil { ids[rel] = resourceID(for: rel) } }
        collectionItemIDs = ids
        for rel in includedRelativePaths { if (labels[rel] ?? "").isEmpty, (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) } }
        var changed = false
        for rel in includedRelativePaths { let before = collectionThumbnails[rel] ?? ""; ensureDefaultThumbnailIfNeeded(for: rel); let after = collectionThumbnails[rel] ?? ""; if before != after, !after.isEmpty { changed = true } }
        if changed { persistToJSON() }
        refreshTree()
    }

    private func persistToJSON() {
        let projectJSONURL = projectDir.appendingPathComponent("_project.json")
        var jsonObj: [String: Any] = [:]
        if let data = try? Data(contentsOf: projectJSONURL), let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] { jsonObj = obj }
        var collectionDict = jsonObj["collection"] as? [String: Any] ?? [:]
        let sortedPaths = includedRelativePaths.sorted()
        var itemsArray: [[String: Any]] = []
        for rel in sortedPaths {
            let fullURL = projectDir.appendingPathComponent(rel)
            var dict: [String: Any] = ["path": rel, "type": inferCollectionType(for: fullURL)]
            if let label = collectionLabels[rel], !label.isEmpty { dict["label"] = label }
            if let summary = collectionSummaries[rel], !summary.isEmpty { dict["summary"] = summary }
            if let thumb = collectionThumbnails[rel], !thumb.isEmpty { dict["thumbnail"] = thumb }
            if let res = collectionItemResources[rel], !res.isEmpty {
                dict["resources"] = res.map { ["type": $0.type, "label": $0.label, "url": $0.url] }
            }
            let rid = collectionItemIDs[rel] ?? resourceID(for: rel)
            collectionItemIDs[rel] = rid
            dict["id"] = rid
            itemsArray.append(dict)
        }
        collectionDict["items"] = itemsArray
        let thumbsDir = thumbnailsFolderURL(for: projectDir)
        let thumbsRel = relativePath(of: thumbsDir, to: projectDir)
        collectionDict["thumbnails"] = thumbsRel
        jsonObj["collection"] = collectionDict
        ensureThumbnailsFolderExists(at: thumbnailsFolderURL(for: projectDir))
        if let outData = try? JSONSerialization.data(withJSONObject: jsonObj, options: [.prettyPrinted]) { try? outData.write(to: projectJSONURL) }
        wiz.saveAction()
        if let root = app.rootURL {
            Task.detached(priority: .background) {
                repairDuplicateProjectIDsIfNeeded(root: root)
            }
        }
    }

    // MARK: - Tree and directory helpers (inspired by FolderPreviewView)
    private func childURLs(of directory: URL) -> [URL] {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return [] }
        return items.filter { !$0.lastPathComponent.hasPrefix("_") }
    }

    private func sortedNodes(_ nodes: [Node]) -> [Node] {
        let sorted = nodes.sorted { a, b in
            if a.isDir != b.isDir { return a.isDir && !b.isDir }
            switch sortOption {
            case .name:
                return a.url.lastPathComponent.localizedCaseInsensitiveCompare(b.url.lastPathComponent) == .orderedAscending
            case .type:
                let aExt = a.url.pathExtension.lowercased()
                let bExt = b.url.pathExtension.lowercased()
                if aExt != bExt { return aExt < bExt }
                return a.url.lastPathComponent.localizedCaseInsensitiveCompare(b.url.lastPathComponent) == .orderedAscending
            }
        }
        return sortAscending ? sorted : sorted.reversed()
    }

    private func buildTree(at root: URL) -> [Node] {
        let children = childURLs(of: root)
        let nodes: [Node] = children.map { url in
            let dir = isDirectory(url)
            if dir {
                var subNodes: [Node] = childURLs(of: url).map { child in
                    let isDirChild = isDirectory(child)
                    return Node(url: child, isDir: isDirChild, children: isDirChild ? buildTree(at: child) : nil)
                }
                if !showIncompatible { subNodes = subNodes.filter { $0.isDir || isAllowedCollectionFile($0.url) } }
                return Node(url: url, isDir: true, children: sortedNodes(subNodes))
            } else {
                return Node(url: url, isDir: false, children: nil)
            }
        }
        let filtered = showIncompatible ? nodes : nodes.filter { $0.isDir || isAllowedCollectionFile($0.url) }
        return sortedNodes(filtered)
    }

    private func refreshTree() {
        allCollectionFiles = scanAllFilesUnder(projectDir)
        tree = buildTree(at: currentURL ?? projectDir)
    }

    private func directoryItems(at url: URL) -> [URL] {
        let fm = FileManager.default
        guard let kids = try? fm.contentsOfDirectory(at: url, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return [] }
        let filtered = kids.filter { !$0.lastPathComponent.hasPrefix("_") }
        return filtered.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    // MARK: - Actions
    private func includeAll() {
        refreshTree()
        let allAllowed = allCollectionFiles.filter { isAllowedCollectionFile($0) }
        includedRelativePaths = Set(allAllowed.map { relativePath(of: $0, to: projectDir) })
        for url in allAllowed {
            let rel = relativePath(of: url, to: projectDir)
            if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
            if (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) }
            ensureDefaultThumbnailIfNeeded(for: rel)
        }
        persistToJSON()
    }

    private func omitAll() { includedRelativePaths.removeAll(); persistToJSON() }

    // MARK: - UI
    public var body: some View {
        VStack(spacing: 12) {
            // Header with breadcrumb and controls
            HStack {
                Text(breadcrumb(for: currentURL ?? projectDir))
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Spacer()
                Picker("View", selection: $viewMode) {
                    Text("List").tag(ViewMode.list)
                    Text("Grid").tag(ViewMode.grid)
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 180)
                Picker("Sort", selection: $sortOption) {
                    ForEach(SortOption.allCases) { opt in Text(opt.title).tag(opt) }
                }
                .pickerStyle(.menu)
                Toggle("Ascending", isOn: $sortAscending).toggleStyle(.switch)
                Toggle("Show incompatible", isOn: $showIncompatible)
            }

            HStack(spacing: 8) {
                Button("Include All", action: includeAll)
                Button("Omit All", action: omitAll)
                Button("Refresh") { refreshTree() }
                Spacer()
            }

            GroupBox("Browse & Pick Files") {
                Group {
                    if viewMode == .list {
                        List {
                            OutlineGroup(tree, children: \.children) { node in
                                let url = node.url
                                let rel = relativePath(of: url, to: projectDir)
                                let allowed = !node.isDir && isAllowedCollectionFile(url)
                                if node.isDir {
                                    HStack(spacing: 6) {
                                        Image(systemName: "folder").foregroundColor(.accentColor)
                                        Text(url.lastPathComponent)
                                        Spacer()
                                        Button { currentURL = url; refreshTree() } label: { Image(systemName: "arrow.right.circle") }
                                            .buttonStyle(.borderless)
                                            .help("Open folder")
                                    }
                                } else {
                                    Toggle(isOn: Binding(get: { includedRelativePaths.contains(rel) }, set: { val in
                                        if val {
                                            includedRelativePaths.insert(rel)
                                            if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
                                            if (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) }
                                            ensureDefaultThumbnailIfNeeded(for: rel)
                                        } else { includedRelativePaths.remove(rel) }
                                        persistToJSON()
                                    })) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "doc")
                                            if allowed { Text(rel) } else { Text("\(rel) (unsupported)").foregroundStyle(.secondary) }
                                        }
                                    }
                                    .disabled(!allowed)
                                }
                            }
                        }
                        .frame(minHeight: 200, maxHeight: 340)
                    } else {
                        ScrollView(.vertical) {
                            let items = directoryItems(at: currentURL ?? projectDir)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                                ForEach(items, id: \.self) { url in
                                    let isDir = isDirectory(url)
                                    let rel = relativePath(of: url, to: projectDir)
                                    let isOn = includedRelativePaths.contains(rel)
                                    VStack(spacing: 8) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 8).fill(Color.secondary.opacity(0.08)).frame(width: 150, height: 150)
                                            if isDir {
                                                Image(systemName: "folder").resizable().scaledToFit().foregroundColor(.accentColor).frame(width: 48, height: 48)
                                            } else if isImageFileURL(url), let img = NSImage(contentsOf: url) {
                                                Image(nsImage: img).resizable().scaledToFit().frame(width: 130, height: 130)
                                            } else {
                                                Image(systemName: "doc").resizable().scaledToFit().frame(width: 48, height: 48).foregroundStyle(.secondary)
                                            }
                                            VStack { HStack { Spacer(); if !isDir {
                                                Toggle("", isOn: Binding(get: { isOn }, set: { val in
                                                    if val {
                                                        includedRelativePaths.insert(rel)
                                                        if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
                                                        if (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) }
                                                        ensureDefaultThumbnailIfNeeded(for: rel)
                                                    } else { includedRelativePaths.remove(rel) }
                                                    persistToJSON()
                                                }))
                                                .toggleStyle(.checkbox)
                                                .labelsHidden()
                                            } }
                                            Spacer() }
                                            .padding(6)
                                        }
                                        Text(url.lastPathComponent).font(.caption).lineLimit(2).multilineTextAlignment(.center).frame(width: 150)
                                    }
                                    .onTapGesture(count: 2) { if isDir { currentURL = url; refreshTree() } }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .frame(minHeight: 200, maxHeight: 340)
                    }
                }
            }

            GroupBox("Selected Items") {
                if includedRelativePaths.isEmpty {
                    Text("No items selected.").foregroundStyle(.secondary).padding(8)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(includedRelativePaths.sorted(), id: \.self) { rel in
                            ZStack(alignment: .topTrailing) {
                                SelectedCollectionItemView(
                                    base: projectDir,
                                    relPath: rel,
                                    projectId: wiz.project.id,
                                    label: Binding(get: { collectionLabels[rel] ?? "" }, set: { collectionLabels[rel] = $0 }),
                                    summary: Binding(get: { collectionSummaries[rel] ?? "" }, set: { collectionSummaries[rel] = $0 }),
                                    thumbnail: Binding(get: { collectionThumbnails[rel] ?? "" }, set: { collectionThumbnails[rel] = $0 }),
                                    resources: Binding(get: { collectionItemResources[rel] ?? [] }, set: { collectionItemResources[rel] = $0 }),
                                    onChooseThumbnail: { chooseThumbnail(for: $0) },
                                    onPersist: { persistToJSON() }
                                )
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.controlBackgroundColor)))

                                Button {
                                    includedRelativePaths.remove(rel)
                                    persistToJSON()
                                } label: {
                                    Image(systemName: "xmark.circle.fill").symbolRenderingMode(.hierarchical).foregroundStyle(.secondary).background(Circle().fill(Color(NSColor.windowBackgroundColor)))
                                }
                                .buttonStyle(.plain)
                                .padding(6)
                                .help("Remove from collection")
                            }
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding()
        .onAppear {
            currentURL = currentURL ?? projectDir
            seedFromJSON()
            refreshTree()
        }
        .onChange(of: projectDir) { _, _ in
            currentURL = projectDir
            seedFromJSON()
            refreshTree()
        }
        .onChange(of: currentURL) { _, _ in refreshTree() }
        .onChange(of: sortOption) { _, _ in tree = buildTree(at: currentURL ?? projectDir) }
        .onChange(of: sortAscending) { _, _ in tree = buildTree(at: currentURL ?? projectDir) }
        .onChange(of: showIncompatible) { _, _ in tree = buildTree(at: currentURL ?? projectDir) }
    }

    private func breadcrumb(for url: URL) -> String {
        let parts = url.pathComponents.suffix(3)
        return parts.joined(separator: "/")
    }
}

