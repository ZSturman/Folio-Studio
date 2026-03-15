//
//  OverviewTab.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct OverviewTab: View {
    @EnvironmentObject var document: ProjectDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
            TextEditor(text: Binding(
                get: { document.model.description },
                set: { document.model.description = $0; try? document.write() }
            ))
            .frame(minHeight: 160)
            Spacer()
        }
        .padding(.vertical, 8)
    }
}
