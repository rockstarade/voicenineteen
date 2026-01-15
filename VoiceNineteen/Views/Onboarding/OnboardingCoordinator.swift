//
//  OnboardingCoordinator.swift
//  VoiceNineteen
//
//  Coordinates the multi-step voice recording onboarding
//

import SwiftUI

struct OnboardingCoordinator: View {
    @StateObject private var recordingViewModel = RecordingViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    @State private var showWelcome = true

    var body: some View {
        ZStack {
            if showWelcome {
                WelcomeView(onStart: {
                    withAnimation {
                        showWelcome = false
                    }
                })
            } else {
                if recordingViewModel.isComplete {
                    CompletionView(onContinue: {
                        hasCompletedOnboarding = true
                    })
                } else {
                    VoiceRecordingView()
                        .environmentObject(recordingViewModel)
                }
            }
        }
        .task {
            await recordingViewModel.checkPermission()
        }
    }
}

struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Icon
                Image(systemName: "waveform.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.white)

                // Title
                VStack(spacing: 12) {
                    Text("Welcome to VoiceNineteen")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)

                    Text("Let's capture your unique voice")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 32)

                // Features
                VStack(alignment: .leading, spacing: 20) {
                    FeatureRow(
                        icon: "mic.fill",
                        title: "3 Simple Recordings",
                        description: "Takes less than 2 minutes"
                    )

                    FeatureRow(
                        icon: "lock.shield.fill",
                        title: "Secure & Private",
                        description: "Your voice data is encrypted"
                    )

                    FeatureRow(
                        icon: "sparkles",
                        title: "AI-Powered",
                        description: "Advanced voice analysis"
                    )
                }
                .padding(.horizontal, 40)

                Spacer()

                // Start button
                Button(action: onStart) {
                    Text("Get Started")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .foregroundColor(Color(hex: "667eea"))
                        .cornerRadius(16)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(Color.white.opacity(0.2))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()
        }
    }
}

struct CompletionView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Checkmark animation
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.white)

                VStack(spacing: 12) {
                    Text("Recordings Complete!")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)

                    Text("Your voice profile is ready")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer()

                // Continue button
                Button(action: onContinue) {
                    Text("Continue")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .foregroundColor(Color(hex: "667eea"))
                        .cornerRadius(16)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 48)
            }
        }
    }
}

#Preview {
    OnboardingCoordinator()
}
