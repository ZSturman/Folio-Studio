//
//  Store.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import Foundation

import SwiftData

public func makeModelContainer() throws -> ModelContainer {
    let containerID = (Bundle.main.object(forInfoDictionaryKey: "CloudKitContainerIdentifier") as? String) ?? "iCloud.com.example.ideas"
    #if DEBUG
    if containerID == "iCloud.com.your.container" {
        print("[Ideas] Warning: Using placeholder CloudKit container ID. Set 'CloudKitContainerIdentifier' in Info.plist and enable iCloud > CloudKit entitlements for both targets.")
    }
    #endif

    let cfg = ModelConfiguration(
        "Default",
        cloudKitDatabase: .private(containerID)
    )
    return try ModelContainer(
        for: Idea.self, Triage.self, Spec.self, ProjectLink.self,
        configurations: cfg
    )
}
