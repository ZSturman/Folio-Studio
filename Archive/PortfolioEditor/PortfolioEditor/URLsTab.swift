//
//  URLsTab.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct URLsTab: View {
    @EnvironmentObject var document: ProjectDocument
    @State private var repo: String = ""
    @State private var demo: String = ""

    var body: some View {
        Form {
            TextField("Repository URL", text: Binding(
                get: { document.model.urls.repo ?? "" },
                set: { document.model.urls.repo = $0.isEmpty ? nil : $0; try? document.write() }
            ))
            TextField("Demo URL", text: Binding(
                get: { document.model.urls.demo ?? "" },
                set: { document.model.urls.demo = $0.isEmpty ? nil : $0; try? document.write() }
            ))
        }
        .padding(.vertical, 8)
    }
}
