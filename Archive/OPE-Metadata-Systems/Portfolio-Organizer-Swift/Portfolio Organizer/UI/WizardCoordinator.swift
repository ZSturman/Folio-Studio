//
//  WizardCoordinator.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation
import SwiftUI
import Combine

final class WizardCoordinator: ObservableObject {
    let original: Project
    @Published var project: Project
    @Published var index: Int = 0
    let config: Config
    let saveAction: () -> Void
    
    private let stepCount = 5

    var isDirty: Bool { project != original }

    init(project: Project, config: Config = .default(), saveAction: @escaping () -> Void) {
        self.original = project
        self.project = project
        self.config = config
        self.saveAction = saveAction
    }

    func updateStatus(_ s: MainStatus) {
        project.status = s
        // Normalize subStatus based on new status options
        let opts = SubStatusOptions.options(for: s, domain: project.domain)
        if opts.isEmpty {
            project.subStatus = nil
        } else {
            let cur = project.subStatus ?? ""
            let values = Set(opts.map { $0.value })
            if !values.contains(cur) {
                project.subStatus = opts.first?.value
            }
        }
    }


    func committedProject() -> Project {
        var p = project
        p.updatedAt = Date()
        return p
    }

    func next() { index = min(index+1, stepCount-1) }
    func prev() { index = max(index-1, 0) }

    // Allow views to request a save of the working project immediately.
    func saveNow() { saveAction() }
}

