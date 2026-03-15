import Foundation
import SwiftUI
import AppKit
import UniformTypeIdentifiers

#if os(macOS)
import Quartz
import QuickLookThumbnailing
#endif

// MARK: - Finder-like tree support
struct FileNode: Identifiable {
    let url: URL
    let isDir: Bool
    var children: [FileNode]? = nil
    var id: String { url.path }
}


public struct CollectionItemsTab: View {
    @EnvironmentObject var app: AppState
    @ObservedObject var wiz: WizardCoordinator
    let projectDir: URL

    @State private var allCollectionFiles: [URL] = []
    @State private var includedRelativePaths: Set<String> = []
    @State private var includedURLs: Set<String> = [] // Added for URL-links
    @State private var newURLText: String = ""        // Added for URL-links input field

    @State private var collectionLabels: [String: String] = [:]
    @State private var collectionSummaries: [String: String] = [:]
    @State private var collectionThumbnails: [String: String] = [:]
    @State private var collectionItemIDs: [String: String] = [:]
    @State private var collectionItemResources: [String: [ResourceLink]] = [:] // per-item resources
    @State private var showIncompatible: Bool = false

    // Tree model and sorting
    @State private var fileTree: [FileNode] = []

    // Folder & markdown creation and preview state (like FolderPreviewView)
    @State private var showingNewSubfolderAlert: Bool = false
    @State private var newSubfolderName: String = ""
    @State private var showingMarkdownEditor: Bool = false
    @State private var markdownText: String = ""
    @State private var markdownFilename: String = "New Note.md"
    @State private var isSavingMarkdown: Bool = false
    #if os(macOS)
    @State private var previewURL: URL? = nil
    #endif

    private enum ViewMode: String, CaseIterable, Identifiable { case list, grid; var id: String { rawValue } }
    @State private var viewMode: ViewMode = .list

    enum SortOption: String, CaseIterable, Identifiable {
        case name
        case type
        var id: String { rawValue }
        var title: String {
            switch self {
            case .name: return "Name"
            case .type: return "Type"
            }
        }
    }
    @State private var sortOption: SortOption = .name
    @State private var sortAscending: Bool = true

    private let allowedCollectionExtensions: Set<String> = [
        "zip", "tar", "gz", "tgz", "bz2", "7z",
        "pdf", "pptx", "ppt", "ppsx", "docx", "doc",
        "xlsx", "xls", "csv",
        "png", "jpg", "jpeg","gif",
        "txt", "md",
        "mp3", "mp4", "avi", "mov",
        "html", "htm",
        "glb"
    ]

    private func isAllowedCollectionFile(_ url: URL) -> Bool {
        guard !isDirectory(url) else { return false }
        let ext = url.pathExtension.lowercased()
        return allowedCollectionExtensions.contains(ext)
    }

    private func relativePath(of url: URL, to base: URL) -> String {
        // Ensure base has trailing slash
        var baseWithSlash = base.absoluteURL
        if !baseWithSlash.path.hasSuffix("/") {
            baseWithSlash.appendPathComponent("")
        }
        return url.path.replacingOccurrences(of: baseWithSlash.path, with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
    }

    private func isDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
        return isDir.boolValue
    }

    private func inferCollectionType(for url: URL) -> String {
        // Same mapping as original spec
        let ext = url.pathExtension.lowercased()
        if allowedCollectionExtensions.contains(ext) {
            return ext
        }
        return "file"
    }

    private func scanAllFilesUnder(_ base: URL) -> [URL] {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: base, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) else { return [] }
        var results: [URL] = []
        for case let url as URL in enumerator {
            let name = url.lastPathComponent
            if name.hasPrefix("_") { continue }
            if isDirectory(url) { continue }
            results.append(url)
        }
        return results.sorted(by: { $0.path < $1.path })
    }

    private func thumbnailsFolderURL(for base: URL) -> URL {
        return base.appendingPathComponent("_collection_thumbnails", isDirectory: true)
    }

    private func ensureThumbnailsFolderExists(at url: URL) {
        let fm = FileManager.default
        if !fm.fileExists(atPath: url.path) {
            try? fm.createDirectory(at: url, withIntermediateDirectories: true)
        }
    }

    private func slugify(_ input: String) -> String {
        let lowered = input.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = lowered.replacingOccurrences(of: "[^\\w\\s-]+", with: "", options: .regularExpression)
        let collapsed = allowed.replacingOccurrences(of: "[\\s-/]+", with: "_", options: .regularExpression)
        let trimmed = collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        return trimmed.isEmpty ? "untitled" : trimmed
    }

    private func isImageFileURL(_ url: URL) -> Bool {
        let ext = url.pathExtension.lowercased()
        return ["png","jpg","jpeg","gif","heic","tiff","bmp","webp"].contains(ext)
    }

    private func resourceID(for relPath: String) -> String {
        // Use the relative path components to create a stable, typesafe id
        return slugify(relPath)
    }

    private func defaultLabel(for relPath: String) -> String {
        let name = URL(fileURLWithPath: relPath).deletingPathExtension().lastPathComponent
        return name
    }

    private func thumbnailFileName(for relPath: String, selectedExt: String? = nil) -> String {
        let rid = collectionItemIDs[relPath] ?? resourceID(for: relPath)
        let ext = (selectedExt?.isEmpty == false ? selectedExt! : projectDir.appendingPathComponent(relPath).pathExtension)
        let cleanExt = ext.isEmpty ? "png" : ext
        return "\(rid)_thumbnail.\(cleanExt)"
    }

    private func ensureDefaultThumbnailIfNeeded(for relPath: String) {
        // If the resource is an image and no thumbnail has been assigned yet, copy it into the thumbnails folder
        guard collectionThumbnails[relPath] == nil || collectionThumbnails[relPath]?.isEmpty == true else { return }
        let fullURL = projectDir.appendingPathComponent(relPath)
        guard isImageFileURL(fullURL) else { return }
        // Ensure an id exists for this item
        if collectionItemIDs[relPath] == nil {
            collectionItemIDs[relPath] = resourceID(for: relPath)
        }
        let thumbsDir = thumbnailsFolderURL(for: projectDir)
        ensureThumbnailsFolderExists(at: thumbsDir)
        let destName = thumbnailFileName(for: relPath)
        let destURL = thumbsDir.appendingPathComponent(destName)
        do {
            // Copy or overwrite to keep in sync with source dimensions
            if FileManager.default.fileExists(atPath: destURL.path) {
                try? FileManager.default.removeItem(at: destURL)
            }
            try FileManager.default.copyItem(at: fullURL, to: destURL)
            let relThumb = relativePath(of: destURL, to: projectDir)
            collectionThumbnails[relPath] = relThumb
        } catch {
            // ignore copy errors
        }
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
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try? FileManager.default.removeItem(at: destURL)
                }
                try FileManager.default.copyItem(at: selected, to: destURL)
                let relPath = relativePath(of: destURL, to: projectDir)
                collectionThumbnails[rel] = relPath
                persistToJSON()
            } catch {
                // ignore error
            }
        }
    }
    
    private func chooseThumbnailForURL(_ urlString: String) {
        #if os(macOS)
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = "Select a thumbnail image"
        panel.directoryURL = projectDir

        if panel.runModal() == .OK, let selected = panel.url {
            let thumbsDir = thumbnailsFolderURL(for: projectDir)
            ensureThumbnailsFolderExists(at: thumbsDir)
            if collectionItemIDs[urlString] == nil { collectionItemIDs[urlString] = resourceID(for: urlString) }
            let ext = selected.pathExtension.isEmpty ? "png" : selected.pathExtension
            let fileName = thumbnailFileName(for: urlString, selectedExt: ext)
            let destURL = thumbsDir.appendingPathComponent(fileName)
            do {
                if FileManager.default.fileExists(atPath: destURL.path) {
                    try? FileManager.default.removeItem(at: destURL)
                }
                try FileManager.default.copyItem(at: selected, to: destURL)
                let relPath = relativePath(of: destURL, to: projectDir)
                collectionThumbnails[urlString] = relPath
                persistToJSON()
            } catch {
                // ignore error
            }
        }
        #endif
    }

    func seedFromJSON() {
        let projectJSONURL = projectDir.appendingPathComponent("_project.json")
        var jsonObj: [String: Any] = [:]
        if let data = try? Data(contentsOf: projectJSONURL),
           let obj = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            jsonObj = obj
        }

        // Scan filesystem for all files under projectDir
        allCollectionFiles = scanAllFilesUnder(projectDir)

        var includedPaths: Set<String> = []
        // Added for URL-link items
        var includedURLs: Set<String> = []
        var labels: [String: String] = [:]
        var summaries: [String: String] = [:]
        var thumbnails: [String: String] = [:]
        var itemResources: [String: [ResourceLink]] = [:]
        var ids: [String: String] = [:]

        if let collection = jsonObj["collection"] as? [String: Any],
           let items = collection["items"] as? [[String: Any]] {
            for it in items {
                // Detect url-link type and add to includedURLs and metadata
                if let type = it["type"] as? String,
                   type == "url-link",
                   let path = it["path"] as? String,
                   path.hasPrefix("http://") || path.hasPrefix("https://") {
                    includedURLs.insert(path)
                    if let label = it["label"] as? String {
                        labels[path] = label
                    }
                    if let summary = it["summary"] as? String {
                        summaries[path] = summary
                    }
                    if let thumb = it["thumbnail"] as? String {
                        thumbnails[path] = thumb
                    }
                    continue
                }

                guard let path = it["path"] as? String else { continue }
                let fullURL = projectDir.appendingPathComponent(path)
                if isAllowedCollectionFile(fullURL) {
                    includedPaths.insert(path)
                    if let label = it["label"] as? String {
                        labels[path] = label
                    }
                    if let summary = it["summary"] as? String {
                        summaries[path] = summary
                    }
                    if let thumb = it["thumbnail"] as? String {
                        thumbnails[path] = thumb
                    }
                    if let resArr = it["resources"] as? [[String: Any]] {
                        var resLinks: [ResourceLink] = []
                        for res in resArr {
                            if let type = res["type"] as? String,
                               let url = res["url"] as? String {
                                let label = res["label"] as? String ?? ""
                                resLinks.append(ResourceLink(type: type, label: label, url: url))
                            }
                        }
                        if !resLinks.isEmpty {
                            itemResources[path] = resLinks
                        }
                    }
                    if let rid = it["id"] as? String, !rid.isEmpty {
                        ids[path] = rid
                    }
                }
            }
        }

        // Prune includedPaths to only those allowed files found on disk
        let allowedPathsSet = Set(allCollectionFiles.map { relativePath(of: $0, to: projectDir) })
        includedRelativePaths = includedPaths.intersection(allowedPathsSet)
        collectionLabels = labels
        collectionSummaries = summaries
        collectionThumbnails = thumbnails
        collectionItemResources = itemResources

        for rel in includedRelativePaths {
            if ids[rel] == nil { ids[rel] = resourceID(for: rel) }
        }
        collectionItemIDs = ids

        for rel in includedRelativePaths {
            if (labels[rel] ?? "").isEmpty, (collectionLabels[rel] ?? "").isEmpty {
                collectionLabels[rel] = defaultLabel(for: rel)
            }
        }

        // Backfill default thumbnails for already-included image items
        var changed = false
        for rel in includedRelativePaths {
            let before = collectionThumbnails[rel] ?? ""
            ensureDefaultThumbnailIfNeeded(for: rel)
            let after = collectionThumbnails[rel] ?? ""
            if before != after, !after.isEmpty { changed = true }
        }
        if changed { persistToJSON() }

        // Set the includedURLs state with collected URL-links
        self.includedURLs = includedURLs
        self.collectionLabels = labels
        self.collectionSummaries = summaries
        self.collectionThumbnails = thumbnails

        // Refresh UI tree after seeding
        refreshFileListAndTree()
    }

    func persistToJSON() {
        let projectJSONURL = projectDir.appendingPathComponent("_project.json")
        var jsonObj: [String: Any] = [:]

        if let data = try? Data(contentsOf: projectJSONURL),
           let obj = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
            jsonObj = obj
        }

        var collectionDict = jsonObj["collection"] as? [String: Any] ?? [:]

        let sortedPaths = includedRelativePaths.sorted()
        var itemsArray: [[String: Any]] = []

        for rel in sortedPaths {
            let fullURL = projectDir.appendingPathComponent(rel)
            var dict: [String: Any] = [
                "path": rel,
                "type": inferCollectionType(for: fullURL)
            ]

            if let label = collectionLabels[rel], !label.isEmpty {
                dict["label"] = label
            }
            if let summary = collectionSummaries[rel], !summary.isEmpty {
                dict["summary"] = summary
            }
            if let thumb = collectionThumbnails[rel], !thumb.isEmpty {
                dict["thumbnail"] = thumb
            }
            if let res = collectionItemResources[rel], !res.isEmpty {
                dict["resources"] = res.map {
                    [
                        "type": $0.type,
                        "label": $0.label,
                        "url": $0.url
                    ]
                }
            }
            // Ensure stable id
            let rid = collectionItemIDs[rel] ?? resourceID(for: rel)
            collectionItemIDs[rel] = rid
            dict["id"] = rid

            itemsArray.append(dict)
        }

        // Append URL-link items with metadata
        for url in includedURLs.sorted() {
            var dict: [String: Any] = ["path": url, "type": "url-link"]
            if let label = collectionLabels[url], !label.isEmpty {
                dict["label"] = label
            }
            if let summary = collectionSummaries[url], !summary.isEmpty {
                dict["summary"] = summary
            }
            if let thumb = collectionThumbnails[url], !thumb.isEmpty {
                dict["thumbnail"] = thumb
            }
            itemsArray.append(dict)
        }

        collectionDict["items"] = itemsArray
        
        let thumbsDir = thumbnailsFolderURL(for: projectDir)
        let thumbsRel = relativePath(of: thumbsDir, to: projectDir)
        collectionDict["thumbnails"] = thumbsRel

        jsonObj["collection"] = collectionDict

        ensureThumbnailsFolderExists(at: thumbnailsFolderURL(for: projectDir))

        if let outData = try? JSONSerialization.data(withJSONObject: jsonObj, options: [.prettyPrinted]) {
            try? outData.write(to: projectJSONURL)
        }
        wiz.saveAction()
        if let root = app.rootURL {
            Task.detached(priority: .background) {
                repairDuplicateProjectIDsIfNeeded(root: root)
            }
        }
    }

    #if os(macOS)
    private func quickLook(_ url: URL) {
        previewURL = url
        QuickLookPanelPresenter.shared.preview(urls: [url])
    }
    #endif

    private func openURL(_ url: URL) {
        #if os(macOS)
        NSWorkspace.shared.open(url)
        #endif
    }

    private func createSubfolder(at base: URL, named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let newURL = base.appendingPathComponent(trimmed, isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: newURL, withIntermediateDirectories: true)
            refreshFileListAndTree()
        } catch { }
    }

    private func saveMarkdown(at base: URL, filename: String, text: String) {
        let trimmed = filename.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let name = trimmed.lowercased().hasSuffix(".md") ? trimmed : trimmed + ".md"
        let url = base.appendingPathComponent(name)
        do {
            try text.data(using: .utf8)?.write(to: url, options: .atomic)
            refreshFileListAndTree()
        } catch { }
    }

    private func childURLs(of directory: URL) -> [URL] {
        let fm = FileManager.default
        guard let items = try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return [] }
        return items.filter { !$0.lastPathComponent.hasPrefix("_") }
    }

    private func sortedNodes(_ nodes: [FileNode]) -> [FileNode] {
        let sorted = nodes.sorted { a, b in
            // Directories first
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

    private func buildTree(at root: URL) -> [FileNode] {
        // Build only immediate children of root for top level
        let children = childURLs(of: root)
        let nodes: [FileNode] = children.map { url in
            let dir = isDirectory(url)
            if dir {
                let subChildrenURLs = childURLs(of: url)
                var subNodes: [FileNode] = subChildrenURLs.map { child in
                    let isDirChild = isDirectory(child)
                    if isDirChild {
                        // Recursively build a shallow tree; deeper levels will be expanded lazily by OutlineGroup via prebuilt structure
                        return FileNode(url: child, isDir: true, children: buildSubtree(at: child))
                    } else {
                        return FileNode(url: child, isDir: false, children: nil)
                    }
                }
                // Apply filtering for incompatible files if needed
                if !showIncompatible {
                    subNodes = subNodes.filter { node in
                        node.isDir || isAllowedCollectionFile(node.url)
                    }
                }
                return FileNode(url: url, isDir: true, children: sortedNodes(subNodes))
            } else {
                return FileNode(url: url, isDir: false, children: nil)
            }
        }
        let filtered = showIncompatible ? nodes : nodes.filter { node in
            node.isDir || isAllowedCollectionFile(node.url)
        }
        return sortedNodes(filtered)
    }

    private func buildSubtree(at directory: URL) -> [FileNode] {
        let children = childURLs(of: directory)
        var nodes: [FileNode] = children.map { url in
            let dir = isDirectory(url)
            if dir {
                return FileNode(url: url, isDir: true, children: buildSubtree(at: url))
            } else {
                return FileNode(url: url, isDir: false, children: nil)
            }
        }
        if !showIncompatible {
            nodes = nodes.filter { node in
                node.isDir || isAllowedCollectionFile(node.url)
            }
        }
        return sortedNodes(nodes)
    }

    private func refreshFileListAndTree() {
        // Re-scan flat list for Include All, etc.
        allCollectionFiles = scanAllFilesUnder(projectDir)
        // Rebuild the tree for UI
        fileTree = buildTree(at: projectDir)
    }

    public var body: some View {
        ScrollView {
            VStack {
                // Added URL input and Add button for url-link items
                HStack {
                    TextField("Paste URL (https://...)", text: $newURLText)
                        .textFieldStyle(.roundedBorder)
                        .frame(minWidth: 200)
                    Button("Add") {
                        let url = newURLText.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard url.hasPrefix("http://") || url.hasPrefix("https://") else { return }
                        includedURLs.insert(url)
                        newURLText = ""
                        persistToJSON()
                    }
                    .disabled(!(newURLText.hasPrefix("http://") || newURLText.hasPrefix("https://")))
                }
                .padding(.bottom, 6)

                GroupBox("Collection Items") {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            
                            Toggle("Show incompatible", isOn: $showIncompatible)
                                .onChange(of: showIncompatible) { fileTree = buildTree(at: projectDir) }
          
                            Spacer()
                            
                            Picker("Sort", selection: $sortOption) {
                                ForEach(SortOption.allCases) { opt in
                                    Text(opt.title).tag(opt)
                                }
                            }
                            .pickerStyle(.menu)
                            Toggle("Ascending", isOn: $sortAscending)
                                .toggleStyle(.switch)
                                .onChange(of: sortOption) { fileTree = buildTree(at: projectDir) }
                                .onChange(of: sortAscending) { fileTree = buildTree(at: projectDir) }

                            Picker("View", selection: $viewMode) {
                                Text("List").tag(ViewMode.list)
                                Text("Grid").tag(ViewMode.grid)
                            }
                            .pickerStyle(.segmented)
                            .frame(maxWidth: 180)

                
                        }
                        HStack {
                            Button {
                                newSubfolderName = ""
                                showingNewSubfolderAlert = true
                            } label: { Label("New Folder…", systemImage: "folder.badge.plus") }
                            .buttonStyle(.borderless)
                            .help("Create a new subfolder at the project root")

                            Button {
                                markdownFilename = "New Note.md"
                                markdownText = """
# New Note

- Write your notes here.
- This is **markdown**.

"""
                                showingMarkdownEditor = true
                            } label: { Label("Add Markdown…", systemImage: "doc.badge.plus") }
                            .buttonStyle(.borderless)
                            .help("Create a markdown file at the project root")
                        }

                        Group {
                            if viewMode == .list {
                                
                                ScrollView(.vertical) {
                                    
                                    OutlineGroup(fileTree, children: \.children) { node in
                                        let fileURL = node.url
                                        let rel = relativePath(of: fileURL, to: projectDir)
                                        let allowed = !node.isDir && isAllowedCollectionFile(fileURL)
                                        let depth = max(0, rel.split(separator: "/").count - 1)

                                        if node.isDir {
                                            HStack(spacing: 4) {
                                                Image(systemName: "folder")
                                                Text(fileURL.lastPathComponent)
                                            }
                                            .padding(.leading, CGFloat(depth) * 16)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .contextMenu {
                                                Button("New Folder…") {
                                                    newSubfolderName = ""
                                                    showingNewSubfolderAlert = true
                                                    // Use projectDir as base when alert commits; folder-specific handled below via captured URL
                                                }
                                                Button("Add Markdown…") {
                                                    markdownFilename = "New Note.md"
                                                    markdownText = "\n# New Note\n\n- Write your notes here.\n- This is **markdown**.\n\n"
                                                    // We'll save at this folder via a temporary state var on commit handled below
                                                    // For simplicity in this context menu, we directly save with a default name
                                                    saveMarkdown(at: fileURL, filename: markdownFilename, text: markdownText)
                                                }
                                            }
                                        } else {
                                            HStack(spacing: 6) {
                                                // Checkbox only controls inclusion
                                                Toggle("", isOn: Binding(get: {
                                                    includedRelativePaths.contains(rel)
                                                }, set: { val in
                                                    if val {
                                                        includedRelativePaths.insert(rel)
                                                        if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
                                                        if (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) }
                                                        ensureDefaultThumbnailIfNeeded(for: rel)
                                                    } else {
                                                        includedRelativePaths.remove(rel)
                                                    }
                                                    persistToJSON()
                                                }))
                                                .toggleStyle(.checkbox)
                                                .labelsHidden()
                                                .disabled(!allowed)

                                                Image(systemName: "doc")
                                                let name = fileURL.lastPathComponent
                                                if allowed {
                                                    Text(name)
                                                        .foregroundColor(.primary)
                                                        .contentShape(Rectangle())
                                                        .onTapGesture { 
                                                            #if os(macOS)
                                                            quickLook(fileURL)
                                                            #else
                                                            openURL(fileURL)
                                                            #endif
                                                        }
                                                } else {
                                                    Text("\(name) (unsupported)").foregroundStyle(.secondary)
                                                }
                                                Spacer()
                                            }
                                            .padding(.leading, CGFloat(depth) * 16)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .contextMenu {
                                                Button("Open") { openURL(fileURL) }
                                                #if os(macOS)
                                                Button("Quick Look") { quickLook(fileURL) }
                                                #endif
                                            }
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .topLeading)
                                }
                            } else {
                                // Grid view: show files only at or under projectDir
                                ScrollView(.vertical) {
                                    let files = allCollectionFiles.filter { showIncompatible ? true : isAllowedCollectionFile($0) }
                                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), spacing: 12)], spacing: 12) {
                                        ForEach(files, id: \.self) { url in
                                            let rel = relativePath(of: url, to: projectDir)
                                            let isOn = includedRelativePaths.contains(rel)
                                            VStack(spacing: 8) {
                                                ZStack {
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .fill(Color.secondary.opacity(0.08))
                                                        .frame(width: 150, height: 150)
                                                    if isImageFileURL(url), let img = NSImage(contentsOf: url) {
                                                        Image(nsImage: img)
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(width: 130, height: 130)
                                                    } else {
                                                        Image(systemName: "doc")
                                                            .resizable()
                                                            .scaledToFit()
                                                            .frame(width: 48, height: 48)
                                                            .foregroundStyle(.secondary)
                                                    }
                                                    VStack {
                                                        HStack {
                                                            Spacer()
                                                            Toggle("", isOn: Binding(get: { isOn }, set: { val in
                                                                if val {
                                                                    includedRelativePaths.insert(rel)
                                                                    if collectionItemIDs[rel] == nil { collectionItemIDs[rel] = resourceID(for: rel) }
                                                                    if (collectionLabels[rel] ?? "").isEmpty { collectionLabels[rel] = defaultLabel(for: rel) }
                                                                    ensureDefaultThumbnailIfNeeded(for: rel)
                                                                } else {
                                                                    includedRelativePaths.remove(rel)
                                                                }
                                                                persistToJSON()
                                                            }))
                                                            .toggleStyle(.checkbox)
                                                            .labelsHidden()
                                                        }
                                                        Spacer()
                                                    }
                                                    .padding(6)
                                                }
                                                Text(url.lastPathComponent)
                                                    .font(.caption)
                                                    .lineLimit(2)
                                                    .multilineTextAlignment(.center)
                                                    .frame(width: 150)
                                            }
                                            .onTapGesture { 
                                                #if os(macOS)
                                                quickLook(url)
                                                #else
                                                openURL(url)
                                                #endif
                                            }
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                                .frame(minHeight: 150, maxHeight: 300, alignment: .topLeading)
                            }
                        }
                        .frame(minHeight: 150, maxHeight: 300, alignment: .topLeading)
                    }
                    .padding(.top, 4)
                }

                GroupBox("Selected Items") {
                    if includedRelativePaths.isEmpty && includedURLs.isEmpty {
                        Text("No items selected.").foregroundStyle(.secondary)
                            .padding(8)
                    } else {
                        VStack(alignment: .leading, spacing: 12) {
                            // Combine file paths and url-links in one list
                            ForEach((includedRelativePaths.sorted() + includedURLs.sorted()), id: \.self) { rel in
                                if rel.hasPrefix("http://") || rel.hasPrefix("https://") {
                                    // Display URL-link item row as a rich editable view
                                    ZStack(alignment: .topTrailing) {
                                        SelectedURLItemView(
                                            base: projectDir,
                                            urlString: rel,
                                            label: Binding(get: { collectionLabels[rel] ?? "" }, set: { collectionLabels[rel] = $0 }),
                                            summary: Binding(get: { collectionSummaries[rel] ?? "" }, set: { collectionSummaries[rel] = $0 }),
                                            thumbnail: Binding(get: { collectionThumbnails[rel] ?? "" }, set: { collectionThumbnails[rel] = $0 }),
                                            onChooseThumbnail: { chooseThumbnailForURL($0) },
                                            onPersist: { persistToJSON() }
                                        )
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding(8)
                                        .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.controlBackgroundColor)))

                                        Button {
                                            includedURLs.remove(rel)
                                            persistToJSON()
                                        } label: {
                                            Image(systemName: "xmark.circle.fill")
                                                .symbolRenderingMode(.hierarchical)
                                                .foregroundStyle(.secondary)
                                                .background(Circle().fill(Color(NSColor.windowBackgroundColor)))
                                        }
                                        .buttonStyle(.plain)
                                        .padding(6)
                                        .help("Remove URL link from collection")
                                    }
                                } else {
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
                                            Image(systemName: "xmark.circle.fill")
                                                .symbolRenderingMode(.hierarchical)
                                                .foregroundStyle(.secondary)
                                                .background(Circle().fill(Color(NSColor.windowBackgroundColor)))
                                        }
                                        .buttonStyle(.plain)
                                        .padding(6)
                                        .help("Remove from collection")
                                    }
                                }
                            }
                        }
                        .padding(.top, 4)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            seedFromJSON()
            refreshFileListAndTree()
        }
        .onChange(of: projectDir) {
            seedFromJSON()
            refreshFileListAndTree()
        }
        .alert("New Subfolder", isPresented: $showingNewSubfolderAlert, actions: {
            TextField("Folder name", text: $newSubfolderName)
            Button("Create") { createSubfolder(at: projectDir, named: newSubfolderName) }
            Button("Cancel", role: .cancel) {}
        })
        .sheet(isPresented: $showingMarkdownEditor) {
            MarkdownEditorSheet(text: $markdownText,
                                isSaving: $isSavingMarkdown,
                                filename: $markdownFilename,
                                showFilenameField: true) { text, filename in
                saveMarkdown(at: projectDir, filename: filename, text: text)
            }
            .frame(minWidth: 600, minHeight: 400)
        }
    }
}

internal struct SelectedCollectionItemView: View {
    @EnvironmentObject var app: AppState
    
    let base: URL
    let relPath: String
    let projectId: String
    @Binding var label: String
    @Binding var summary: String
    @Binding var thumbnail: String
    @Binding var resources: [ResourceLink]
    let onChooseThumbnail: (String) -> Void
    let onPersist: () -> Void

    private func hasNaturalThumbnail() -> Bool {
        let ext = URL(fileURLWithPath: relPath).pathExtension.lowercased()
        let imageExts: Set<String> = ["png","jpg","jpeg","gif","heic","tiff","bmp","webp"]
        let videoExts: Set<String> = ["mp4","mov","avi","m4v"]
        let modelExts: Set<String> = ["glb","usdz"]
        return imageExts.contains(ext) || videoExts.contains(ext) || modelExts.contains(ext)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(relPath).font(.headline)
                    TextField("Label", text: Binding(get: { label }, set: { label = $0; onPersist() }))
                        .textFieldStyle(.roundedBorder)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Description").font(.caption).foregroundStyle(.secondary)
                        TextEditor(text: Binding(get: { summary }, set: { summary = $0; onPersist() }))
                            .frame(minHeight: 60, maxHeight: 100)
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
                    }
                    HStack(spacing: 8) {
                        if let url = resolvedThumbnailURL(base: base, thumbString: thumbnail),
                           let img = NSImage(contentsOf: url) {
                            Image(nsImage: img)
                                .resizable()
                                .interpolation(.high)
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 56, height: 56)
                                .cornerRadius(6)
                                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.2)))
                        }
                        if !hasNaturalThumbnail() {
                            Button("Choose Thumbnail…") { onChooseThumbnail(relPath) }
                            if !thumbnail.isEmpty {
                                Text(thumbnail)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                                Button("Clear") { thumbnail = ""; onPersist() }
                                    .buttonStyle(.borderless)
                            }
                        }
                    }
                }
                Spacer()
            }

            DisclosureGroup("Resources for this item") {
                ResourceEditorView(
                    resources: Binding(get: { resources }, set: { resources = $0 }),
                    projectDir: base,
                    excludeProjectID: projectId,
                    onChange: { onPersist() }
                )
                .environmentObject(app)
                .padding(.top, 6)
            }
        }
    }

    private func resolvedThumbnailURL(base: URL, thumbString: String) -> URL? {
        if thumbString.isEmpty { return nil }
        if thumbString.hasPrefix("http://") || thumbString.hasPrefix("https://") {
            return URL(string: thumbString)
        }
        if thumbString.hasPrefix("file://") {
            return URL(string: thumbString)
        }
        return base.appendingPathComponent(thumbString)
    }
}

internal struct SelectedURLItemView: View {
    @EnvironmentObject var app: AppState

    let base: URL
    let urlString: String
    @Binding var label: String
    @Binding var summary: String
    @Binding var thumbnail: String
    let onChooseThumbnail: (String) -> Void
    let onPersist: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(urlString).font(.headline).lineLimit(1).truncationMode(.middle)
            TextField("Label", text: Binding(get: { label }, set: { label = $0; onPersist() }))
                .textFieldStyle(.roundedBorder)
            VStack(alignment: .leading, spacing: 4) {
                Text("Description").font(.caption).foregroundStyle(.secondary)
                TextEditor(text: Binding(get: { summary }, set: { summary = $0; onPersist() }))
                    .frame(minHeight: 60, maxHeight: 100)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
            }
            HStack(spacing: 8) {
                if let url = resolvedThumbnailURL(base: base, thumbString: thumbnail),
                   let img = NSImage(contentsOf: url) {
                    Image(nsImage: img)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 56, height: 56)
                        .cornerRadius(6)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.2)))
                }
                Button("Choose Thumbnail…") { onChooseThumbnail(urlString) }
                if !thumbnail.isEmpty {
                    Text(thumbnail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                    Button("Clear") { thumbnail = ""; onPersist() }
                        .buttonStyle(.borderless)
                }
            }
        }
    }

    private func resolvedThumbnailURL(base: URL, thumbString: String) -> URL? {
        if thumbString.isEmpty { return nil }
        if thumbString.hasPrefix("http://") || thumbString.hasPrefix("https://") {
            return URL(string: thumbString)
        }
        if thumbString.hasPrefix("file://") {
            return URL(string: thumbString)
        }
        return base.appendingPathComponent(thumbString)
    }
}

