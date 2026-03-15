//
//  Portfolio_OrganizerTests.swift
//  Portfolio OrganizerTests
//
//  Created by Zachary Sturman on 9/29/25.
//

import Testing
@testable import Portfolio_Organizer
import Foundation

@Suite("Portfolio Organizer Performance Tests")
struct Portfolio_OrganizerTests {
    @Test("Project loading should be fast enough")
    func testProjectLoadingPerformance() async throws {
        // Simulate loading a project directory as ProjectWizardHost/onAppear would
        let testProjectDir = URL(fileURLWithPath: "/tmp/TestProjectDir", isDirectory: true)
        let fileManager = FileManager.default
        try? fileManager.createDirectory(at: testProjectDir, withIntermediateDirectories: true)
        let projectJSON = testProjectDir.appendingPathComponent("_project.json")
        // Write a minimal valid _project.json if necessary
        if !fileManager.fileExists(atPath: projectJSON.path) {
            let minimalProject: [String: Any] = ["title": "Test", "domain": "example", "summary": "...", "visibility": "private", "tags": []]
            let data = try JSONSerialization.data(withJSONObject: minimalProject, options: [])
            try data.write(to: projectJSON)
        }

        // This mimics what ProjectWizardHost does on appear
        let start = Date()
        let hasJSON = fileManager.fileExists(atPath: projectJSON.path)
        if hasJSON {
            // Pretend to create a wizard and load the project into memory
            do {
                let data = try Data(contentsOf: projectJSON)
                let _ = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                // Real app: WizardCoordinator(project: ..., ...)
            } catch {
                // Fail the test if we can't decode the minimal project
                #expect(false, "Project JSON could not be decoded: \(error)")
            }
        }
        let elapsed = Date().timeIntervalSince(start)
        // If this takes longer than 1 second, flag as a problem
        #expect(elapsed < 1.0, "Project loading is too slow: \(elapsed) seconds")
    }

    @Test("Tab expansion and data-loading should be fast enough")
    func testTabDataLoadingPerformance() async throws {
        // This is a proxy for .onAppear logic in tab views like GeneralInfoTab or ThumbnailTab
        // Since we can't directly test SwiftUI view .onAppear, test the data-loading helpers used
        let testDir = URL(fileURLWithPath: "/tmp/TestProjectDirTab", isDirectory: true)
        let jsonURL = testDir.appendingPathComponent("_project.json")
        let fileManager = FileManager.default
        try? fileManager.createDirectory(at: testDir, withIntermediateDirectories: true)
        if !fileManager.fileExists(atPath: jsonURL.path) {
            let minimalProject: [String: Any] = [
                "title": "TestTab",
                "domain": "example",
                "summary": "...",
                "visibility": "private",
                "tags": [],
                "collection": ["items": []]
            ]
            let data = try JSONSerialization.data(withJSONObject: minimalProject, options: [])
            try data.write(to: jsonURL)
        }

        let start = Date()
        do {
            let data = try Data(contentsOf: jsonURL)
            let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any]
            let tags = obj?["tags"] as? [String] ?? []
            let collection = (obj?["collection"] as? [String: Any])?["items"] as? [[String: Any]] ?? []
            // Simulate tab state updating, e.g., GeneralInfoTab/ReviewTab
            _ = tags.count + collection.count
        } catch {
            #expect(false, "Failed to decode project/tab JSON: \(error)")
        }
        let elapsed = Date().timeIntervalSince(start)
        #expect(elapsed < 1.0, "Tab expansion/loading is too slow: \(elapsed) seconds")
    }
}

// Note: If these tests pass but UI is still slow, the problem may be SwiftUI rendering, excessive state propagation, or file system sandboxing. In that case, consider profiling UI thread and checking for excessive .onAppear/onChange triggers or large file reads.

