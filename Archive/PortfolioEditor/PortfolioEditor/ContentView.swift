//
//  ContentView.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var document: ProjectDocument
    @EnvironmentObject var registry: ProjectRegistry

    var body: some View {
        NavigationView {
            SidebarView()
            EditorContainerView()
        }
        .onAppear { registry.activeDocument = document }
    }
}
