//
//  AuthService.swift
//  VoiceNineteen
//
//  Backend authentication service
//

import Foundation
import AuthenticationServices

class AuthService {
    // TODO: Initialize Firebase or Supabase here

    func hasValidSession() -> Bool {
        // Check for stored auth token
        return UserDefaults.standard.string(forKey: "authToken") != nil
    }

    func getCurrentUser() -> User? {
        // Retrieve current user from storage
        guard let userData = UserDefaults.standard.data(forKey: "currentUser") else {
            return nil
        }
        return try? JSONDecoder().decode(User.self, from: userData)
    }

    func signUp(email: String, password: String, name: String) async throws -> User {
        // TODO: Implement Firebase/Supabase signup

        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        // For now, create mock user
        let user = User(id: UUID().uuidString, email: email, name: name)
        saveUser(user)
        return user
    }

    func login(email: String, password: String) async throws -> User {
        // TODO: Implement Firebase/Supabase login

        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        // Validate credentials (mock)
        guard email.contains("@") else {
            throw AuthError.invalidEmail
        }

        guard password.count >= 6 else {
            throw AuthError.invalidPassword
        }

        // Create mock user
        let user = User(id: UUID().uuidString, email: email, name: "User")
        saveUser(user)
        return user
    }

    func signInWithApple() async throws -> User {
        // TODO: Implement Apple Sign In

        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_000_000_000)

        let user = User(id: UUID().uuidString, email: "user@icloud.com", name: "Apple User")
        saveUser(user)
        return user
    }

    func signOut() {
        UserDefaults.standard.removeObject(forKey: "authToken")
        UserDefaults.standard.removeObject(forKey: "currentUser")
    }

    private func saveUser(_ user: User) {
        // Save auth token
        UserDefaults.standard.set(UUID().uuidString, forKey: "authToken")

        // Save user data
        if let userData = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(userData, forKey: "currentUser")
        }
    }
}

enum AuthError: LocalizedError {
    case invalidEmail
    case invalidPassword
    case networkError

    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Please enter a valid email address"
        case .invalidPassword:
            return "Password must be at least 6 characters"
        case .networkError:
            return "Network error. Please try again."
        }
    }
}
