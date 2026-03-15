//
//  SidebarView.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var document: ProjectDocument
    @EnvironmentObject var registry: ProjectRegistry

    var body: some View {
        List(selection: .constant(document.model.id)) {
            Section("This Project") {
                HStack {
                    Image(systemName: "doc.text")
                    Text(document.model.title)
                }
            }
            Section("Open Projects") {
                ForEach(registry.allOpenSummaries, id: \.id) { item in
                    HStack {
                        Image(systemName: "link")
                        Text(item.title)
                    }
                }
            }
        }
        .listStyle(SidebarListStyle())
        .frame(minWidth: 220)
    }
}
