//
//  Skip05App.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 02.10.2025.
//

import SwiftUI

@main
struct Skip05App: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    let persistenceController = PersistenceController.shared

    @State private var isLoggedIn = false
    private let keychain = KeychainService()

    var body: some Scene {
        WindowGroup {
            RootView(isLoggedIn: $isLoggedIn)
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

struct RootView: View {
    @Binding var isLoggedIn: Bool
    private let keychain = KeychainService()

    var body: some View {
        Group {
            if isLoggedIn {
                ContentView()
            } else {
                LoginView(onLoginSuccess: { isLoggedIn = true })
            }
        }
        .task {
            await checkStoredCredentials()
        }
    }

    func checkStoredCredentials() async {
        guard let creds = keychain.loadCredentials() else { return }
        if await keychain.tryAuth(creds) {
            isLoggedIn = true
        } else {
            keychain.clearCredentials()
        }
    }
}

