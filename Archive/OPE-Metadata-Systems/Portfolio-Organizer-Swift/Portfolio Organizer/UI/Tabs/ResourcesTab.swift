//
//  StepG_ResourcesView.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct ResourcesTab: View {
    @ObservedObject var wiz: WizardCoordinator
    @EnvironmentObject var app: AppState
    var projectDir: URL? = nil

    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            VStack(alignment: .leading, spacing: 12) {
                ResourceEditorView(
                    resources: Binding(get: { wiz.project.resources }, set: { wiz.project.resources = $0 }),
                    projectDir: projectDir,
                    excludeProjectID: wiz.project.id,
                    onChange: { wiz.saveAction() }
                )
            }
            .environmentObject(app)
            .padding()
        }
    }
}
