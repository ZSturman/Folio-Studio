import Foundation
import Combine
import SwiftUI

// Shared metadata model for projects discovered in the repository tree.
struct ProjectMeta: Identifiable, Hashable {
    let id: String
    let title: String
    let domains: [String]
    let status: String // "public" or "private" (or other)
}

final class ProjectIndex: ObservableObject {
    @MainActor @Published private(set) var allMetas: [ProjectMeta] = []
    @MainActor @Published private(set) var metaByID: [String: ProjectMeta] = [:]
    @MainActor @Published private(set) var allDomains: [String] = []
    @MainActor @Published private(set) var hadDuplicateIDs: Bool = false

    // Build the index in the background and publish to the main actor.
    func load(root: URL, excludeProjectID: String?) {
        Task.detached(priority: .utility) { [excludeProjectID] in
            let (metas, domains, dict, hadDupes) = await Self.buildIndex(root: root, excludeProjectID: excludeProjectID)
            await MainActor.run {
                self.allMetas = metas
                self.allDomains = domains
                self.metaByID = dict
                self.hadDuplicateIDs = hadDupes
            }
        }
    }

    private static func buildIndex(root: URL, excludeProjectID: String?) async -> ([ProjectMeta], [String], [String: ProjectMeta], Bool) {
        var metas: [ProjectMeta] = []
        var domainSet: Set<String> = []
        var dict: [String: ProjectMeta] = [:]
        var seenIDs: Set<String> = []
        var foundDupes = false

        let fm = FileManager.default
        let accessed = root.startAccessingSecurityScopedResource()
        defer { if accessed { root.stopAccessingSecurityScopedResource() } }

        if let enumerator = fm.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey, .isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) {
            while let url = (enumerator.nextObject() as? URL) {
                if url.lastPathComponent == "_project.json" {
                    if let meta = readProjectMeta(from: url) {
                        // Exclude if needed
                        if let exclude = excludeProjectID, !exclude.isEmpty, meta.id == exclude { continue }
                        metas.append(meta)
                        for d in meta.domains { domainSet.insert(d) }
                        if seenIDs.contains(meta.id) { foundDupes = true } else { seenIDs.insert(meta.id) }
                        if dict[meta.id] == nil { dict[meta.id] = meta }
                    }
                }
            }
        }

        let allDomains = domainSet.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        // Sort metas by title (fall back to id)
        let sortedMetas: [ProjectMeta] = metas.sorted {
            ($0.title.isEmpty ? $0.id : $0.title)
                .localizedCaseInsensitiveCompare($1.title.isEmpty ? $1.id : $1.title) == .orderedAscending
        }

        return (sortedMetas, allDomains, dict, foundDupes)
    }
}

// JSON reader shared with the index builder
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
