//
//  EditorContainerView.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct EditorContainerView: View {
    @EnvironmentObject var document: ProjectDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ProjectHeaderView()
            TabView {
                OverviewTab().tabItem { Label("Overview", systemImage: "text.alignleft") }
                MediaTab().tabItem { Label("Media", systemImage: "photo.on.rectangle") }
                ReferenceTab().tabItem { Label("References", systemImage: "tray") }
                RelationsTab().tabItem { Label("Relations", systemImage: "arrow.triangle.branch") }
                URLsTab().tabItem { Label("URLs", systemImage: "link") }
            }
        }
        .padding()
    }
}
