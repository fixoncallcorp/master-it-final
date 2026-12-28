//
//  master_itApp.swift
//  master it
//
//  Created by acot on 7/6/26.
//

import SwiftUI
import Foundation

@main
struct master_itApp: App {
    let persistenceController: PersistenceController = {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--test-in-memory-store") || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return PersistenceController(inMemory: true)
        }
        #endif
        return PersistenceController.shared
    }()

    var body: some Scene {
        WindowGroup {
            if persistenceController.loadError != nil {
                ContentUnavailableView(
                    "Saved data unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text("Your saved data could not be opened. Close the app and try again.")
                )
            } else {
                ContentView()
                    .environment(\.managedObjectContext, persistenceController.container.viewContext)
            }
        }
    }
}
