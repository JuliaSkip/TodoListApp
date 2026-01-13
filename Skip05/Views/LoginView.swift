//
//  LoginView.swift
//  Skip05
//
//  Created by Скіп Юлія Ярославівна on 16.10.2025.
//
import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var showError = false
    @State private var loginErrorMessage = ""
    @FocusState private var focusedField: Field?

    let keychain = KeychainService()
    var onLoginSuccess: (() -> Void)?

    enum Field { case email, password }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [.red.opacity(0.7), .red.opacity(0.3)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .onTapGesture { focusedField = nil }

            VStack(spacing: 24) {
                Text("TODO LIST")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .focused($focusedField, equals: .email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(12)
                        .foregroundColor(.white)

                    SecureField("Password", text: $password)
                        .focused($focusedField, equals: .password)
                        .padding()
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(12)
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 32)

                Button(action: { Task { await login() } }) {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .red))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                    } else {
                        Text("Log In")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .foregroundColor(.red.opacity(0.7))
                            .cornerRadius(12)
                            .shadow(radius: 5)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.top, 10)

                Spacer()
            }
            .padding(.top, 100)
        }
        .alert("Login Failed", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(loginErrorMessage)
        }
    }

    func login() async {
        guard !email.isEmpty, !password.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        if await keychain.tryAuth((email, password)) {
            keychain.saveCredentials(email: email, password: password)
            onLoginSuccess?()
        } else {
            keychain.clearCredentials()
            loginErrorMessage = "Invalid email or password. Please try again."
            showError = true
        }
    }
}

