//
//  ProjectHeaderView.swift
//  PortfolioEditor
//
//  Created by Zachary Sturman on 10/30/25.
//

import SwiftUI

struct ProjectHeaderView: View {
    @EnvironmentObject var document: ProjectDocument

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Title", text: Binding(
                get: { document.model.title },
                set: { document.model.title = $0; try? document.write() }
            ))
            .font(.title)

            HStack(spacing: 16) {
                Picker("Status", selection: Binding(
                    get: { document.model.status },
                    set: { document.model.status = $0; try? document.write() }
                )) {
                    ForEach(ProjectStatus.allCases) { s in
                        Text(s.rawValue.capitalized).tag(s)
                    }
                }
                DatePicker("Created", selection: Binding(
                    get: { document.model.created },
                    set: { document.model.created = $0; try? document.write() }
                ), displayedComponents: .date)
                DatePicker("Updated", selection: .constant(document.model.updated), displayedComponents: .date)
                    .disabled(true)
            }

            TagEditorView(tags: Binding(
                get: { document.model.tags },
                set: { document.model.tags = $0; try? document.write() }
            ))
        }
    }
}
