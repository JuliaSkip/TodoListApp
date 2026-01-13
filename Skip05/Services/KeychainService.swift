//
//  KeychainService.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 19.10.2025.
//

import KeychainAccess
import Foundation

final class KeychainService {
    private let keychain = Keychain(service: "keychainService.todo.app")

    func saveCredentials(email: String, password: String) {
        do {
            try keychain.set(email, key: "userEmail")
            try keychain.set(password, key: "userPassword")
        } catch {
            print("Keychain save error: \(error)")
        }
    }

    func loadCredentials() -> (email: String, password: String)? {
        do {
            guard let email = try keychain.get("userEmail"),
                  let password = try keychain.get("userPassword")
            else { return nil }
            return (email, password)
        } catch {
            print("Keychain read error: \(error)")
            return nil
        }
    }

    func clearCredentials() {
        do {
            try keychain.remove("userEmail")
            try keychain.remove("userPassword")
        } catch {
            print("Keychain clear error: \(error)")
        }
    }
    
    func tryAuth(_ creds: (email: String, password: String)) async -> Bool {
        guard let url = URL(string: "http://127.0.0.1:8080/auth") else { return false }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode([
            "username": creds.email,
            "password": creds.password
        ])

        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            let status = try JSONDecoder().decode(Int.self, from: data)
            return status == 200
        } catch {
            return false
        }
    }
    
    
    func saveTaskText(for taskId: String, _ text: String) {
        do {
            try keychain.set(text, key: taskId)
        } catch {
            print("Keychain save error: \(error)")
        }
    }
    
    func loadTaskText(for taskId: String) -> String? {
        do {
            guard let text = try keychain.get(taskId) else { return nil }
            return text
        } catch {
            print("Keychain read error: \(error)")
            return nil
        }
    }
    
    func clearAllData() {
        do {
            try keychain.removeAll()
            print("All Keychain data cleared")
        } catch {
            print("Failed to clear Keychain: \(error)")
        }
    }


}

