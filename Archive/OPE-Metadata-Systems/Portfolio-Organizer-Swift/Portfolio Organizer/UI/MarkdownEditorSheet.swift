//
//  MarkdownEditorSheet.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 10/8/25.
//

import Foundation
import SwiftUI

// MARK: - Reusable Markdown Editor Sheet
struct MarkdownEditorSheet: View {
    @Binding var text: String
    @Binding var isSaving: Bool
    @Binding var filename: String
    var showFilenameField: Bool = true
    var onSave: (String, String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                if showFilenameField {
                    TextField("Filename.md", text: $filename)
                        .textFieldStyle(.roundedBorder)
                        .frame(maxWidth: 240)
                } else {
                    Text(filename).font(.headline)
                }
                Spacer()
                Button("Save") {
                    onSave(text, filename)
                    dismiss()
                }.disabled(isSaving)
                Button("Close") { dismiss() }
            }
            .padding(.bottom, 4)

            TextEditor(text: $text)
                .font(.body.monospaced())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.secondary.opacity(0.3)))
        }
        .padding()
    }
}

