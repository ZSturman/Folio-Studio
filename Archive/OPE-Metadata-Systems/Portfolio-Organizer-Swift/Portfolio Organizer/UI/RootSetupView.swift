//
//  RootSetupView.swift
//  Portfolio Organizer
//
//  Created by Zachary Sturman on 9/29/25.
//

import Foundation
import SwiftUI
import AppKit
import OSLog

struct RootSetupView: View {
    @EnvironmentObject var app: AppState

    @State private var userConfirmedRoot = false
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "PortfolioOrganizer", category: "PreBuild")
    @State private var isPrebuilding = false
    @State private var showToast = false
    @State private var toastMessage: String? = nil
    
    var body: some View {
        NavigationSplitView {
            ZStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Portfolio Root").font(.headline)
                    HStack {
                        Text(app.rootURL?.path ?? "No root selected")
                            .lineLimit(1)
                        Spacer()
                        Button("Choose…") { pickRoot() }
                            .disabled(isPrebuilding)
                        if userConfirmedRoot {
                            Button("Pre-Build") { preBuild() }
                                .disabled(app.rootURL == nil || isPrebuilding)
                        }
                        if isPrebuilding {
                            ProgressView()
                                .controlSize(.small)
                                .padding(.leading, 4)
                        }
//                        Button("Default Setup") { createDefaultSetup() }
//                            .disabled(app.rootURL == nil || !userConfirmedRoot)
                    }
                    Divider()
                    if userConfirmedRoot {
                        List(app.domains, id: \.self, selection: $app.selectedDomain) { url in
                            Text(url.lastPathComponent)
                        }
                    } else {
                        Text("Choose a root to list domains")
                    }
                }
                .padding()

                // Toast overlay
                if showToast, let message = toastMessage {
                    Text(message)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.thinMaterial)
                        .cornerRadius(8)
                        .shadow(radius: 2)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .padding(.top, 8)
                }
            }
        } content: {
            if let domain = app.selectedDomain {
                DomainProjectSplitView(domainURL: domain)
                    .id(domain)
            } else {
                Text("Select a domain")
            }
        } detail: {
            ProjectWizardHost()
        }
        .onChange(of: app.selectedDomain) {
            app.selectedProjectDir = nil
        }
        .onAppear { userConfirmedRoot = false }
    }

    func pickRoot() {
        app.promptForRootDirectory()
        userConfirmedRoot = true
    }

    func preBuild() {
        guard let root = app.rootURL else { return }
        logger.info("Pre-build started for root: \(root.path, privacy: .public)")
        isPrebuilding = true
        showToast = false
        toastMessage = nil

        DispatchQueue.global(qos: .userInitiated).async {
            let accessed = root.startAccessingSecurityScopedResource()
            defer { if accessed { root.stopAccessingSecurityScopedResource() } }
            var buildError: Error?
            do {
                try generateProjectJSONs(root: root)
            } catch {
                buildError = error
            }

            DispatchQueue.main.async {
                self.isPrebuilding = false
                if let err = buildError {
                    self.logger.error("Pre-build failed: \(String(describing: err), privacy: .public)")
                    self.toastMessage = "Pre-build failed: \(err.localizedDescription)"
                } else {
                    self.logger.info("Pre-build completed successfully")
                    self.toastMessage = "Pre-build completed"
                }
                withAnimation {
                    self.showToast = true
                }
                // Auto-hide toast after 2 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation {
                        self.showToast = false
                    }
                }
                self.app.reloadDomains()
            }
        }
    }

    func createDefaultSetup() {
        guard let root = app.rootURL else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            let accessed = root.startAccessingSecurityScopedResource()
            defer { if accessed { root.stopAccessingSecurityScopedResource() } }
            for name in ["Creative","Technology","Expository"] {
                let dir = root.appendingPathComponent(name, isDirectory: true)
                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            }
            DispatchQueue.main.async { app.reloadDomains() }
        }
    }
}

