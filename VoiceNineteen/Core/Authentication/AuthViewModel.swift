//
//  AuthViewModel.swift
//  VoiceNineteen
//
//  Handles authentication state and logic
//

import SwiftUI
import Combine

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let authService = AuthService()
    private var cancellables = Set<AnyCancellable>()

    init() {
        checkAuthStatus()
    }

    func checkAuthStatus() {
        // Check if user has valid session
        isAuthenticated = authService.hasValidSession()
        if isAuthenticated {
            currentUser = authService.getCurrentUser()
        }
    }

    func signUp(email: String, password: String, name: String) async {
        await MainActor.run { isLoading = true }

        do {
            let user = try await authService.signUp(email: email, password: password, name: name)
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func login(email: String, password: String) async {
        await MainActor.run { isLoading = true }

        do {
            let user = try await authService.login(email: email, password: password)
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func signInWithApple() async {
        await MainActor.run { isLoading = true }

        do {
            let user = try await authService.signInWithApple()
            await MainActor.run {
                self.currentUser = user
                self.isAuthenticated = true
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func signOut() {
        authService.signOut()
        isAuthenticated = false
        currentUser = nil
    }
}
