//
//  InboxView.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation
import SwiftUI
import SwiftData

struct InboxView: View {
    @Query(sort: \Idea.createdAt, order: .reverse) private var ideas: [Idea]
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(ideas) { idea in
                    NavigationLink(value: idea) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(idea.title).font(.headline)
                                Text("\(idea.category.rawValue.capitalized) • \(idea.contentType.rawValue)")
                                    .font(.caption).foregroundStyle(.secondary)
                                if !idea.potentialMediums.isEmpty {
                                    Text(idea.potentialMediums.joined(separator: ", "))
                                        .font(.caption2).foregroundStyle(.secondary)
                                }
                            }
                            Spacer()
                            Text("\(completionEstimate(for: idea))%")
                                .font(.caption2)
                                .padding(6).background(.secondary.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
            }
            .navigationTitle("Ideas")
            .toolbar { Button("+") { showingNew = true } }
            .sheet(isPresented: $showingNew) { NewIdeaSheet() }
            .navigationDestination(for: Idea.self) { TriageAndPromptsView(idea: $0) }
        }
    }
}
