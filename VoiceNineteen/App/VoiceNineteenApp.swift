//
//  VoiceNineteenApp.swift
//  VoiceNineteen
//
//  Main app entry point
//

import SwiftUI

@main
struct VoiceNineteenApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var storeKitManager = StoreKitManager()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authViewModel)
                .environmentObject(storeKitManager)
                .onAppear {
                    Task {
                        await storeKitManager.loadProducts()
                    }
                }
        }
    }
}

// Root view that handles navigation based on app state
struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var storeKitManager: StoreKitManager
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasPremium") private var hasPremium = false

    var body: some View {
        Group {
            if !authViewModel.isAuthenticated {
                // Step 1: Authentication
                LoginView()
            } else if !hasCompletedOnboarding {
                // Step 2: Voice Recording Onboarding
                OnboardingCoordinator()
            } else if !hasPremium {
                // Step 3: Paywall
                PaywallView()
            } else {
                // Step 4: Main App
                MainTabView()
            }
        }
        .animation(.easeInOut, value: authViewModel.isAuthenticated)
        .animation(.easeInOut, value: hasCompletedOnboarding)
        .animation(.easeInOut, value: hasPremium)
    }
}
