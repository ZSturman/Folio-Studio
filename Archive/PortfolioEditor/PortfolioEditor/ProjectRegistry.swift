//
//  ProjectRegistry.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import Foundation
import Combine

@MainActor final class ProjectRegistry: ObservableObject {
    static let shared = ProjectRegistry()

    @Published private(set) var open: [UUID: WeakBox<ProjectDocument>] = [:]
    @Published var activeDocument: ProjectDocument? = nil

    func register(_ doc: ProjectDocument) {
        Task { @MainActor in
            open[doc.model.id] = WeakBox(value: doc)
            prune()
        }
    }

    func unregister(_ doc: ProjectDocument) {
        Task { @MainActor in
            open.removeValue(forKey: doc.model.id)
            prune()
        }
    }

    func resolve(_ id: UUID) -> ProjectDocument? {
        return open[id]?.value
    }

    var allOpenSummaries: [(id: UUID, title: String)] {
        return open.compactMap { key, box in
            guard let d = box.value else { return nil }
            return (key, d.model.title)
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    @MainActor private func prune() {
        open = open.filter { $0.value.value != nil }
    }
}

final class WeakBox<T: AnyObject> {
    weak var value: T?
    init(value: T?) { self.value = value }
}
