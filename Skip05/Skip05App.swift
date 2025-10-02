//
//  Skip05App.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import SwiftUI

@main
struct Skip05App: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
