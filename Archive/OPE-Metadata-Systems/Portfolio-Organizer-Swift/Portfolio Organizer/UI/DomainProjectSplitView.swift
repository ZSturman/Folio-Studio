//
//  DomainProjectSplitView.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation
import SwiftUI

struct DomainProjectSplitView: View {

    @EnvironmentObject var app: AppState
    let domainURL: URL
    @State private var projects: [String] = []
    @State private var specialFolders: [URL] = []
    @State private var filterRequiresFollowUpOnly: Bool = false
    @State private var filterVisibilityPublic: Bool = true
    @State private var filterVisibilityPrivate: Bool = true
    @State private var filterFeaturedOnly: Bool = false
    @State private var filterNeedsReviewOnly: Bool = false
    @State private var reloadStamp: Date = .now

    var body: some View {
        VStack {
            HStack {
                Text(domainURL.lastPathComponent).font(.title3)
                Spacer()
                Menu("Filter") {
                    Toggle("Requires follow up", isOn: $filterRequiresFollowUpOnly)
                    Toggle("Featured only", isOn: $filterFeaturedOnly)
                    Toggle("Needs review", isOn: $filterNeedsReviewOnly)
                    Divider()
                    Toggle("Public", isOn: $filterVisibilityPublic)
                    Toggle("Private", isOn: $filterVisibilityPrivate)
                }
                Button("New Project") { newProject() }
                Button { reloadStamp = .now; refresh() } label: { Image(systemName: "arrow.clockwise") }
            }
            TabView {
                // Main projects tab (excludes underscore-wrapped folders)
                List(filteredAndSortedProjects(), id: \.self) { name in
                    let dir = domainURL.appendingPathComponent(name, isDirectory: true)
                    Button(action: { load(name) }) {
                        HStack(spacing: 8) {
                            // Leading icon for Project vs Not A Project
                            if hasProjectJSON(in: dir) {
                                Image(systemName: statusIcon(for: dir)).foregroundColor(.accentColor)
                            } else {
                                Image(systemName: "folder").foregroundColor(.secondary)
                            }

                            // Title and optional file count
                            Text(name)
                            if !hasProjectJSON(in: dir) {
                                Text("(\(nonProjectFileCount(in: dir)))")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            // Reviewed indicator (needs attention if reviewed == false)
                            if needsAttention(dir) {
                                Label("Needs review", systemImage: "exclamationmark.circle.fill")
                                    .labelStyle(.iconOnly)
                                    .foregroundColor(.orange)
                                    .help("Not reviewed yet")
                            }
                            // Visibility indicator (public/private)
                            if let vis = readVisibility(in: dir) {
                                Image(systemName: vis == "public" ? "globe" : "lock.fill")
                                    .foregroundColor(vis == "public" ? .blue : .secondary)
                                    .help(vis.capitalized)
                            }

                            Spacer()

                            // Unsaved changes indicator for currently selected project
                            if app.dirtyProjects.contains(dir) {
                                Circle().fill(Color.orange).frame(width: 8, height: 8)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .id(reloadStamp)
                .tabItem {
                    Label("Projects", systemImage: "folder")
                }

                // Tabs for each special folder (starts and ends with underscore)
                ForEach(specialFolders, id: \.self) { folder in
                    SpecialFolderListView(parentURL: folder, reloadStamp: reloadStamp) { subfolderName in
                        loadSpecial(parentURL: folder, name: subfolderName)
                    }
                    .environmentObject(app)
                    .tabItem {
                        Label(displayName(for: folder.lastPathComponent), systemImage: "folder")
                    }
                }
            }
        }
        .padding()
        .onAppear { refresh() }
        .onChange(of: domainURL) {
            refresh()
        }
    }

    func refresh() {
        let fm = FileManager.default
        var normal: [String] = []
        var specials: [URL] = []
        if let kids = try? fm.contentsOfDirectory(at: domainURL, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) {
            for k in kids {
                let isDir = (try? k.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                guard isDir else { continue }
                let name = k.lastPathComponent
                if isUnderscoreWrapped(name) {
                    specials.append(k)
                } else {
                    normal.append(name)
                }
            }
        }
        normal.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        specials.sort { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        projects = normal
        specialFolders = specials
    }

    func isUnderscoreWrapped(_ name: String) -> Bool {
        return name.hasPrefix("_") && name.hasSuffix("_") && name.count >= 2
    }

    func displayName(for raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        guard let first = trimmed.first else { return raw }
        let rest = trimmed.dropFirst().lowercased()
        return String(first).uppercased() + rest
    }

    func readRequiresFollowUp(in dir: URL) -> Bool? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return obj["requiresFollowUp"] as? Bool
    }

    func readStarred(in dir: URL) -> Bool? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return obj["starred"] as? Bool
    }

    func readReviewed(in dir: URL) -> Bool? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return obj["reviewed"] as? Bool
    }

    func filteredAndSortedProjects() -> [String] {
        var result: [String] = []
        for name in projects {
            let dir = domainURL.appendingPathComponent(name, isDirectory: true)
            // Must have a _project.json to evaluate filters; if missing, exclude when any filter is active
            if hasProjectJSON(in: dir) {
                // Filter by requiresFollowUp if requested
                if filterRequiresFollowUpOnly {
                    let follow = readRequiresFollowUp(in: dir) ?? false
                    if follow == false { continue }
                }
                // Filter by visibility
                if let vis = readVisibility(in: dir) {
                    let isPublic = vis == "public"
                    let isPrivate = vis == "private"
                    var passes = false
                    if isPublic && filterVisibilityPublic { passes = true }
                    if isPrivate && filterVisibilityPrivate { passes = true }
                    if !passes { continue }
                } else {
                    // If no visibility specified, exclude when any visibility filter is toggled off
                    if !(filterVisibilityPublic && filterVisibilityPrivate) { continue }
                }
                // Filter by featured (starred)
                if filterFeaturedOnly {
                    let starred = readStarred(in: dir) ?? false
                    if starred == false { continue }
                }
                // Filter by needs review (reviewed == false)
                if filterNeedsReviewOnly {
                    // readReviewed returns Optional<Bool>; treat nil as not passing the filter
                    if readReviewed(in: dir) != false { continue }
                }
                result.append(name)
            } else {
                // If there's no project JSON, include only when no JSON-dependent filters are applied
                // i.e., requiresFollowUp, featured, needsReview must be off, and both visibility toggles must be on
                if !filterRequiresFollowUpOnly && !filterFeaturedOnly && !filterNeedsReviewOnly && filterVisibilityPublic && filterVisibilityPrivate {
                    result.append(name)
                }
            }
        }
        result.sort { lhs, rhs in
            lhs.localizedCaseInsensitiveCompare(rhs) == .orderedAscending
        }
        return result
    }

    func load(_ name: String) {
        app.pickProject(domainURL: domainURL, projectName: name)
    }

    func newProject() {
        let alert = NSAlert()
        alert.messageText = "New Project Name"
        let field = NSTextField(string: "")
        alert.accessoryView = field
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")
        if alert.runModal() == .alertFirstButtonReturn {
            let name = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty else { return }
            let dir = domainURL.appendingPathComponent(name, isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            app.pickProject(domainURL: domainURL, projectName: name)
            refresh()
        }
    }

    func loadSpecial(parentURL: URL, name: String) {
        // parentURL is the special folder (e.g., .../Technology/_IDEAS_)
        let projectDir = parentURL.appendingPathComponent(name, isDirectory: true)
        // Ensure we keep the top-level domain (the owner of the special folder)
        let topDomainURL = domainURL
        app.pickProjectPreservingTopDomain(topDomainURL: topDomainURL, projectDir: projectDir)
    }

    func hasProjectJSON(in dir: URL) -> Bool {
        let file = dir.appendingPathComponent("_project.json")
        return FileManager.default.fileExists(atPath: file.path)
    }

    func readProjectStatus(in dir: URL) -> String? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return obj["status"] as? String
    }

    func statusIcon(for dir: URL) -> String {
        switch (readProjectStatus(in: dir) ?? "").lowercased() {
        case "on_hold": return "pause.circle"
        case "in_progress": return "hammer"
        case "done": return "checkmark.seal"
        case "archived": return "archivebox"
        default: return "doc"
        }
    }

    func nonProjectFileCount(in dir: URL) -> Int {
        let fm = FileManager.default
        guard let kids = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return 0 }
        // Count files and subfolders excluding the _project.json file
        return kids.filter { $0.lastPathComponent != "_project.json" }.count
    }

    func isCurrentlySelected(_ dir: URL) -> Bool {
        return app.selectedProjectDir == dir
    }
    
    func readVisibility(in dir: URL) -> String? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return (obj["visibility"] as? String)?.lowercased()
    }
    func needsAttention(_ dir: URL) -> Bool {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
        if let r = obj["reviewed"] as? Bool { return r == false }
        let type = (obj["type"] as? String) ?? ""
        return type == "idea"
    }
}

private struct SpecialFolderListView: View {
    let parentURL: URL
    let onSelect: (String) -> Void
    let reloadStamp: Date
    @State private var subfolders: [String] = []
    @EnvironmentObject var app: AppState

    init(parentURL: URL, reloadStamp: Date, onSelect: @escaping (String) -> Void) {
        self.parentURL = parentURL
        self.onSelect = onSelect
        self.reloadStamp = reloadStamp
    }

    func hasProjectJSON(in dir: URL) -> Bool {
        let file = dir.appendingPathComponent("_project.json")
        return FileManager.default.fileExists(atPath: file.path)
    }
    func readProjectStatus(in dir: URL) -> String? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return obj["status"] as? String
    }
    func statusIcon(for dir: URL) -> String {
        switch (readProjectStatus(in: dir) ?? "").lowercased() {
        case "on_hold": return "pause.circle"
        case "in_progress": return "hammer"
        case "done": return "checkmark.seal"
        case "archived": return "archivebox"
        case "needs_refactor": return "arrow.triangle.2.circlepath"
        case "to_incorporate": return "arrow.merge"
        default: return "doc"
        }
    }
    func nonProjectFileCount(in dir: URL) -> Int {
        let fm = FileManager.default
        guard let kids = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles]) else { return 0 }
        return kids.filter { $0.lastPathComponent != "_project.json" }.count
    }
    func isCurrentlySelected(_ dir: URL) -> Bool {
        return app.selectedProjectDir == dir
    }

    func readVisibility(in dir: URL) -> String? {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return (obj["visibility"] as? String)?.lowercased()
    }
    func needsAttention(_ dir: URL) -> Bool {
        let url = dir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: url),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
        if let r = obj["reviewed"] as? Bool { return r == false }
        let type = (obj["type"] as? String) ?? ""
        return type == "idea"
    }

    var body: some View {
        List(subfolders, id: \.self) { name in
            let dir = parentURL.appendingPathComponent(name, isDirectory: true)
            Button(action: { onSelect(name) }) {
                HStack(spacing: 8) {
                    if hasProjectJSON(in: dir) {
                        Image(systemName: statusIcon(for: dir)).foregroundColor(.accentColor)
                    } else {
                        Image(systemName: "folder").foregroundColor(.secondary)
                    }
                    Text(name)
                    if !hasProjectJSON(in: dir) {
                        Text("(\(nonProjectFileCount(in: dir)))").font(.caption).foregroundColor(.secondary)
                    }
                    // Reviewed indicator (needs attention if reviewed == false)
                    if needsAttention(dir) {
                        Label("Needs review", systemImage: "exclamationmark.circle.fill")
                            .labelStyle(.iconOnly)
                            .foregroundColor(.orange)
                            .help("Not reviewed yet")
                    }
                    // Visibility indicator (public/private)
                    if let vis = readVisibility(in: dir) {
                        Image(systemName: vis == "public" ? "globe" : "lock.fill")
                            .foregroundColor(vis == "public" ? .blue : .secondary)
                            .help(vis.capitalized)
                    }
                    Spacer()
                    if app.dirtyProjects.contains(dir) {
                        Circle().fill(Color.orange).frame(width: 8, height: 8)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .id(reloadStamp)
        .onAppear { refresh() }
        .onChange(of: parentURL) { refresh() }
        .onChange(of: reloadStamp) { refresh() }
    }

    private func refresh() {
        subfolders = (try? PortfolioScanner.listProjects(in: parentURL)) ?? []
    }
}

