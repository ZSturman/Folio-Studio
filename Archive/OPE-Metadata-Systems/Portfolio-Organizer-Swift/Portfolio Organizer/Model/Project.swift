//
//  Project.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation

struct ResourceLink: Codable, Identifiable, Equatable {
    var id = UUID()
    var type: String; var label: String; var url: String
}

enum Reviewed: Codable, Equatable {
    case bool(Bool)
    case date(Date)
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let b = try? c.decode(Bool.self) { self = .bool(b); return }
        if let s = try? c.decode(String.self), let d = ISO8601DateFormatter().date(from: s) { self = .date(d); return }
        self = .bool(false)
    }
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .bool(let b): try c.encode(b)
        case .date(let d): try c.encode(ISO8601DateFormatter().string(from: d))
        }
    }
}

struct Project: Codable, Equatable {
    var id: String
    var domain: String
    var title: String
    var subtitle: String
    var summary: String
    var visibility: String
    var category: String?
    var mediums: [String]
    var genres: [String]
    var topics: [String]
    var status: MainStatus
    var subStatus: String?
    var tags: [String]
    var resources: [ResourceLink]
    var thumbnail: String?
    var createdAt: Date
    var updatedAt: Date
    var reviewed: Reviewed
    var starred: Bool
    var description: String
    var story: String
    var requiresFollowUp: Bool

    enum CodingKeys: String, CodingKey {
        case id, domain, type, title, subtitle, summary, visibility, category
        case mediums, genres, topics
        case status, subStatus, tags, resources, thumbnail, createdAt, updatedAt, reviewed
        case starred, description, story, requiresFollowUp
        // Legacy/compatibility keys (decode-only):
        case tech_category, tech_medium, creative_genres, expo_topic
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decodeIfPresent(String.self, forKey: .id) ?? ""
        domain = try container.decodeIfPresent(String.self, forKey: .domain) ?? ""

        // Decode legacy status string first to determine if legacy "idea"
        let legacyStatusString = (try container.decodeIfPresent(String.self, forKey: .status) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let wasIdea = legacyStatusString == "idea"

        // Map legacy/camelCase values to the unified snake_case MainStatus
        func mapLegacyStatus(_ s: String) -> MainStatus? {
            switch s {
            case "on_hold": return .onHold
            case "in_progress": return .inProgress
            case "done": return .done
            case "archived": return .archived
            // legacy camelCase values
            case "onHold": return .onHold
            case "inProgress": return .inProgress
            case "completed": return .done
            default: return nil
            }
        }

        if wasIdea {
            // Legacy files sometimes encoded status as "idea"; treat as on-hold idea
            status = .onHold
        } else if let s = MainStatus(rawValue: legacyStatusString) {
            status = s
        } else if let s = mapLegacyStatus(legacyStatusString) {
            status = s
        } else {
            status = .inProgress
        }


        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle) ?? ""
        summary = try container.decodeIfPresent(String.self, forKey: .summary) ?? ""
        visibility = try container.decodeIfPresent(String.self, forKey: .visibility) ?? "private"
        category = try container.decodeIfPresent(String.self, forKey: .category)

        if let decodedMediums = try container.decodeIfPresent([String].self, forKey: .mediums) {
            mediums = decodedMediums
        } else if let legacyTechMedium = try container.decodeIfPresent(TechMedium.self, forKey: .tech_medium) {
            mediums = legacyTechMedium.values
        } else {
            mediums = []
        }

        if let decodedGenres = try container.decodeIfPresent([String].self, forKey: .genres) {
            genres = decodedGenres
        } else if let legacyGenres = try container.decodeIfPresent([String].self, forKey: .creative_genres) {
            genres = legacyGenres
        } else {
            genres = []
        }

        if let decodedTopics = try container.decodeIfPresent([String].self, forKey: .topics) {
            topics = decodedTopics
        } else if let legacyTopic = try container.decodeIfPresent(String.self, forKey: .expo_topic) {
            topics = legacyTopic.isEmpty ? [] : [legacyTopic]
        } else {
            topics = []
        }

        subStatus = try container.decodeIfPresent(String.self, forKey: .subStatus)
        tags = try container.decodeIfPresent([String].self, forKey: .tags) ?? []
        resources = try container.decodeIfPresent([ResourceLink].self, forKey: .resources) ?? []
        thumbnail = try container.decodeIfPresent(String.self, forKey: .thumbnail)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date()
        reviewed = try container.decodeIfPresent(Reviewed.self, forKey: .reviewed) ?? .bool(false)
        starred = try container.decodeIfPresent(Bool.self, forKey: .starred) ?? false
        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        story = try container.decodeIfPresent(String.self, forKey: .story) ?? ""
        requiresFollowUp = try container.decodeIfPresent(Bool.self, forKey: .requiresFollowUp) ?? false
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(domain, forKey: .domain)
        try container.encode(title, forKey: .title)
        try container.encode(subtitle, forKey: .subtitle)
        try container.encode(summary, forKey: .summary)
        try container.encode(visibility, forKey: .visibility)
        try container.encodeIfPresent(category, forKey: .category)
        try container.encode(mediums, forKey: .mediums)
        try container.encode(genres, forKey: .genres)
        try container.encode(topics, forKey: .topics)
        try container.encode(status, forKey: .status)
        try container.encodeIfPresent(subStatus, forKey: .subStatus)
        try container.encode(tags, forKey: .tags)
        try container.encode(resources, forKey: .resources)
        try container.encodeIfPresent(thumbnail, forKey: .thumbnail)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
        try container.encode(reviewed, forKey: .reviewed)
        try container.encode(starred, forKey: .starred)
        try container.encode(description, forKey: .description)
        try container.encode(story, forKey: .story)
        try container.encode(requiresFollowUp, forKey: .requiresFollowUp)
        // Intentionally do not encode legacy keys: tech_category, tech_medium, creative_genres, expo_topic
    }

    init(
        id: String,
        domain: String,
        title: String,
        subtitle: String,
        summary: String,
        visibility: String,
        category: String?,
        mediums: [String],
        genres: [String],
        topics: [String],
        status: MainStatus,
        subStatus: String?,
        tags: [String],
        resources: [ResourceLink],
        thumbnail: String?,
        createdAt: Date,
        updatedAt: Date,
        reviewed: Reviewed,
        starred: Bool = false,
        description: String = "",
        story: String = "",
        requiresFollowUp: Bool = false
    ) {
        self.id = id
        self.domain = domain
        self.title = title
        self.subtitle = subtitle
        self.summary = summary
        self.visibility = visibility
        self.category = category
        self.mediums = mediums
        self.genres = genres
        self.topics = topics
        self.status = status
        self.subStatus = subStatus
        self.tags = tags
        self.resources = resources
        self.thumbnail = thumbnail
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.reviewed = reviewed
        self.starred = starred
        self.description = description
        self.story = story
        self.requiresFollowUp = requiresFollowUp
    }

    // MARK: - Classification helpers (known vs custom)

    struct ClassificationPartition: Equatable {
        let known: [String]
        let custom: [String]
    }

    /// Partition mediums/genres/topics into known vs custom given allowed sets.
    func partitionedClassification(
        allowedMediums: Set<String>,
        allowedGenres: Set<String>,
        allowedTopics: Set<String>
    ) -> (mediums: ClassificationPartition, genres: ClassificationPartition, topics: ClassificationPartition) {
        let mediumsKnown = mediums.filter { allowedMediums.contains($0) }
        let mediumsCustom = mediums.filter { !allowedMediums.contains($0) }
        let genresKnown = genres.filter { allowedGenres.contains($0) }
        let genresCustom = genres.filter { !allowedGenres.contains($0) }
        let topicsKnown = topics.filter { allowedTopics.contains($0) }
        let topicsCustom = topics.filter { !allowedTopics.contains($0) }
        return (
            mediums: .init(known: mediumsKnown, custom: mediumsCustom),
            genres: .init(known: genresKnown, custom: genresCustom),
            topics: .init(known: topicsKnown, custom: topicsCustom)
        )
    }

    /// Convenience to check if any custom (Other) selections exist.
    func hasCustomClassification(
        allowedMediums: Set<String>,
        allowedGenres: Set<String>,
        allowedTopics: Set<String>
    ) -> Bool {
        let parts = partitionedClassification(allowedMediums: allowedMediums, allowedGenres: allowedGenres, allowedTopics: allowedTopics)
        return !parts.mediums.custom.isEmpty || !parts.genres.custom.isEmpty || !parts.topics.custom.isEmpty
    }

    /// Provider for domain/category-scoped allowed options.
    protocol ClassificationCatalog {
        func mediums(for domain: String, category: String?) -> Set<String>
        func genres(for domain: String, category: String?) -> Set<String>
        func topics(for domain: String, category: String?) -> Set<String>
    }

    /// Partition using a catalog that determines allowed options by domain/category.
    func partitionedClassification(using catalog: ClassificationCatalog) -> (mediums: ClassificationPartition, genres: ClassificationPartition, topics: ClassificationPartition) {
        let allowedM = catalog.mediums(for: domain, category: category)
        let allowedG = catalog.genres(for: domain, category: category)
        let allowedT = catalog.topics(for: domain, category: category)
        return partitionedClassification(allowedMediums: allowedM, allowedGenres: allowedG, allowedTopics: allowedT)
    }

    /// Whether this project has any custom values relative to the supplied catalog.
    func hasCustomClassification(using catalog: ClassificationCatalog) -> Bool {
        let parts = partitionedClassification(using: catalog)
        return !parts.mediums.custom.isEmpty || !parts.genres.custom.isEmpty || !parts.topics.custom.isEmpty
    }

    // Legacy decode helper for previous tech_medium formats
    struct TechMedium: Codable, Equatable { // accept string or array
        var values: [String]
        init(values: [String] = []) { self.values = values }
        init(from decoder: Decoder) throws {
            let c = try decoder.singleValueContainer()
            if let s = try? c.decode(String.self) { values = s.isEmpty ? [] : [s] ; return }
            values = try c.decode([String].self)
        }
        func encode(to encoder: Encoder) throws {
            if values.count == 1 { var c = encoder.singleValueContainer(); try c.encode(values[0]); return }
            var c = encoder.singleValueContainer(); try c.encode(values)
        }
    }

    static func empty() -> Project {
        .init(id: "", domain: "", title: "", subtitle: "", summary: "", visibility: "private",
              category: nil, mediums: [], genres: [], topics: [],
              status: .onHold, subStatus: nil, tags: [],
              resources: [], thumbnail: nil, createdAt: Date(), updatedAt: Date(),
              reviewed: .bool(false), starred: false, description: "", story: "")
    }

    static func seed(domain: String, folder: String, isIdea: Bool) -> Project {
        .init(id: folder.lowercased().replacingOccurrences(of: " ", with: "_"),
             
              domain: domain, title: folder, subtitle: "", summary: "", visibility: "private",
              category: nil, mediums: [], genres: [], topics: [],
              status: isIdea ? .onHold : .inProgress, subStatus: nil,
              tags: [], resources: [], thumbnail: nil, createdAt: Date(), updatedAt: Date(),
              reviewed: .bool(false), starred: false, description: "", story: "")
    }
}

