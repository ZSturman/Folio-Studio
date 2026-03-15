//
//  IdeasAppApp.swift
//  IdeasApp
//
//  Created by Zachary Sturman on 9/22/25.
//

import SwiftUI
import SwiftData

@main
struct IdeasAppApp: App {
    var sharedModelContainer: ModelContainer = {
        do {
            return try makeModelContainer()
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            InboxView()
        }
        .modelContainer(sharedModelContainer)
    }
}
