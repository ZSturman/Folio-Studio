//
//  ProjectModel.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import Foundation

enum ProjectStatus: String, Codable, CaseIterable, Identifiable {
    case draft, published, archived
    var id: String { rawValue }
}

struct ReferenceItem: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var path: String                  // relative to project root
    var tags: [String] = []
}

struct ProjectURLs: Codable {
    var repo: String?
    var demo: String?
}

struct ProjectModel: Codable, Identifiable {
    var id: UUID = UUID()
    var title: String = "Untitled"
    var status: ProjectStatus = .draft
    var created: Date = Date()
    var updated: Date = Date()
    var description: String = ""
    var tags: [String] = []
    var images: [String] = []         // relative paths
    var reference: [ReferenceItem] = []
    var related: [UUID] = []
    var urls: ProjectURLs = .init()
}
