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
        if ProcessInfo.processInfo.arguments.contains("--test-in-memory-store") {
            return PersistenceController(inMemory: true)
        }
        #endif
        return PersistenceController.shared
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
