//
//  JSONViewerSheet.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 11/4/25.
//

import SwiftUI

struct JSONViewerSheet: View {
    let text: String
    let filename: String
    let isLoading: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(filename).font(.headline)
                Spacer()
                Button("Copy") {
                    #if os(macOS)
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(text, forType: .string)
                    #endif
                }
                Button("Close") { dismiss() }
            }
            .padding()

            Divider()

            ScrollView {
                if isLoading {
                    VStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.regular)
                        Text("Loading…")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
                } else if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text("(No content)\n\nIf the file is large, please wait a moment or try again.")
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                } else {
                    Text(text)
                        .textSelection(.enabled)
                        .font(.system(.body, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
            }
        }
    }
}

