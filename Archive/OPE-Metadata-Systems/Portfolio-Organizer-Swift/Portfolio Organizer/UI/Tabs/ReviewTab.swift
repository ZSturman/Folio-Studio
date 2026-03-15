import Foundation
import SwiftUI

struct ReviewTab: View {
    @ObservedObject var wiz: WizardCoordinator
    let projectDir: URL

    @State private var collectionItems: [CollectionItemReview] = []
    @State private var projectThumbnail: String = ""

    struct CollectionItemReview: Identifiable {
        let id = UUID()
        let path: String
        let label: String
        let summary: String
        let thumbnail: String
        let resources: [ResourceLink]
        let type: String
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Group {
                    Text("Review Changes").font(.title2)
                    if wiz.isDirty {
                        Text("You have unsaved changes.").foregroundColor(.orange)
                    } else {
                        Text("No changes since last save.").foregroundColor(.secondary)
                    }
                    Toggle("Requires follow up", isOn: Binding(get: { wiz.project.requiresFollowUp }, set: { wiz.project.requiresFollowUp = $0 }))
                        .toggleStyle(.switch)
                }
                Divider()
                section(title: "Basics") {
                    LabeledContent("Title", value: wiz.project.title)
                    LabeledContent("Summary", value: wiz.project.summary)
                    LabeledContent("Visibility", value: wiz.project.visibility)
                    LabeledContent("Status", value: wiz.project.status.rawValue + (SubStatusOptions.label(for: wiz.project.status, domain: wiz.project.domain, value: wiz.project.subStatus).map { " (\($0))" } ?? ""))
                }
                section(title: "Classification") {
                    LabeledContent("Domain", value: wiz.project.domain)
                    if let c = wiz.project.category { LabeledContent("Category", value: c) }
                    if !wiz.project.mediums.isEmpty { LabeledContent("Mediums", value: wiz.project.mediums.joined(separator: ", ")) }
                    if !wiz.project.genres.isEmpty { LabeledContent("Genres", value: wiz.project.genres.joined(separator: ", ")) }
                    if !wiz.project.topics.isEmpty { LabeledContent("Topics", value: wiz.project.topics.joined(separator: ", ")) }
                }
                section(title: "Thumbnail") {
                    if projectThumbnail.isEmpty {
                        Text("No thumbnail set.").foregroundColor(.secondary)
                    } else {
                        LabeledContent("Thumbnail", value: projectThumbnail)
                    }
                }
                section(title: "Resources") {
                    if wiz.project.resources.isEmpty {
                        Text("No resources added.").foregroundColor(.secondary)
                    } else {
                        ForEach(wiz.project.resources) { r in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.label.isEmpty ? r.url : r.label).font(.headline)
                                Text("\(r.type) • \(r.url)").font(.caption).foregroundColor(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                section(title: "Collection Items") {
                    if collectionItems.isEmpty {
                        Text("None").foregroundColor(.secondary)
                    } else {
                        ForEach(collectionItems) { item in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.label.isEmpty ? item.path : item.label).font(.headline)
                                Text("\(item.type) • \(item.path)").font(.caption).foregroundColor(.secondary)
                                if !item.thumbnail.isEmpty {
                                    Text("Thumbnail: \(item.thumbnail)").font(.caption)
                                }
                                if !item.summary.isEmpty {
                                    Text(item.summary).font(.caption)
                                }
                                if !item.resources.isEmpty {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Resources").font(.caption).foregroundStyle(.secondary)
                                        ForEach(item.resources) { r in
                                            Text("• \(r.label.isEmpty ? r.url : r.label) — \(r.type)").font(.caption2)
                                        }
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                Spacer(minLength: 20)
            }
            .padding()
        }
        .onAppear { loadReviewMetadata(); loadCollectionForReview() }
        .onChange(of: projectDir) { loadReviewMetadata(); loadCollectionForReview() }
    }

    @ViewBuilder
    func section(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            content()
            Divider()
        }
    }

    private func loadReviewMetadata() {
        let file = projectDir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: file),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return }

        if let thumb = obj["thumbnail"] as? String {
            projectThumbnail = thumb
        } else {
            projectThumbnail = ""
        }
    }

    private func loadCollectionForReview() {
        collectionItems.removeAll()
        let file = projectDir.appendingPathComponent("_project.json")
        guard let data = try? Data(contentsOf: file),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let coll = obj["collection"] as? [String: Any],
              let items = coll["items"] as? [[String: Any]] else { return }
        for it in items {
            let path = (it["path"] as? String) ?? ""
            let label = (it["label"] as? String) ?? ""
            let summary = (it["summary"] as? String) ?? ""
            let thumbnail = (it["thumbnail"] as? String) ?? ""
            let type = (it["type"] as? String) ?? "file"
            var resources: [ResourceLink] = []
            if let resArr = it["resources"] as? [[String: Any]] {
                for r in resArr {
                    let type = (r["type"] as? String) ?? ""
                    let label = (r["label"] as? String) ?? ""
                    let url = (r["url"] as? String) ?? ""
                    resources.append(ResourceLink(type: type, label: label, url: url))
                }
            }
            collectionItems.append(CollectionItemReview(path: path, label: label, summary: summary, thumbnail: thumbnail, resources: resources, type: type))
        }
    }
}

struct ProjectSummaryView: View {
    @ObservedObject var wiz: WizardCoordinator

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Project Summary").font(.largeTitle).bold()
            if wiz.isDirty {
                Text("⚠️ You have unsaved changes.").foregroundColor(.red).bold()
            } else {
                Text("All changes are saved.").foregroundColor(.green).bold()
            }
            Divider()
            Text("Title: \(wiz.project.title)").font(.headline)
            if !wiz.project.summary.isEmpty {
                Text("Summary: \(wiz.project.summary)").font(.body)
            }
            HStack {
                Text("Visibility:").bold()
                Text(wiz.project.visibility)
            }
            HStack {
                Text("Status:").bold()
                Text(wiz.project.status.rawValue + (SubStatusOptions.label(for: wiz.project.status, domain: wiz.project.domain, value: wiz.project.subStatus).map { " (\($0))" } ?? ""))
            }
            Divider()
            Text("Classification").font(.headline)
            VStack(alignment: .leading, spacing: 4) {
                Text("Domain: \(wiz.project.domain)")
                if let c = wiz.project.category { Text("Category: \(c)") }
                if !wiz.project.mediums.isEmpty {
                    Text("Mediums: \(wiz.project.mediums.joined(separator: ", "))")
                }
                if !wiz.project.genres.isEmpty {
                    Text("Genres: \(wiz.project.genres.joined(separator: ", "))")
                }
                if !wiz.project.topics.isEmpty {
                    Text("Topics: \(wiz.project.topics.joined(separator: ", "))")
                }
            }
            Divider()
            Text("Resources").font(.headline)
            if wiz.project.resources.isEmpty {
                Text("No resources added.")
            } else {
                ForEach(wiz.project.resources) { r in
                    VStack(alignment: .leading) {
                        Text(r.label.isEmpty ? r.url : r.label).font(.subheadline).bold()
                        Text("\(r.type) • \(r.url)").font(.caption)
                    }
                }
            }
        }
        .padding()
    }
}
