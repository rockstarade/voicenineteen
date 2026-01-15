//
//  MainTabView.swift
//  VoiceNineteen
//
//  Main app tab navigation
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            RecordingsListView()
                .tabItem {
                    Label("Recordings", systemImage: "waveform")
                }
                .tag(1)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(2)
        }
        .accentColor(Color(hex: "667eea"))
    }
}

struct HomeView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Welcome Back!")
                            .font(.system(size: 32, weight: .bold))

                        Text("Continue improving your voice")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 20)

                    // Stats cards
                    HStack(spacing: 16) {
                        StatCard(
                            title: "Recordings",
                            value: "12",
                            icon: "mic.fill",
                            color: Color(hex: "667eea")
                        )

                        StatCard(
                            title: "Progress",
                            value: "87%",
                            icon: "chart.line.uptrend.xyaxis",
                            color: Color(hex: "764ba2")
                        )
                    }
                    .padding(.horizontal)

                    // Quick actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.headline)
                            .padding(.horizontal)

                        ActionCard(
                            title: "New Recording",
                            description: "Start a new voice session",
                            icon: "mic.circle.fill",
                            color: Color(hex: "667eea")
                        )

                        ActionCard(
                            title: "Voice Analysis",
                            description: "View your voice insights",
                            icon: "waveform.circle.fill",
                            color: Color(hex: "764ba2")
                        )

                        ActionCard(
                            title: "Practice Exercises",
                            description: "Improve your voice skills",
                            icon: "speaker.wave.3.fill",
                            color: Color.orange
                        )
                    }

                    Spacer(minLength: 40)
                }
            }
            .navigationBarHidden(true)
            .background(Color(.systemGroupedBackground))
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Spacer()
            }

            Text(value)
                .font(.system(size: 28, weight: .bold))

            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

struct ActionCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color

    var body: some View {
        Button(action: {
            // Action handler
        }) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(color)
                    .frame(width: 60, height: 60)
                    .background(color.opacity(0.1))
                    .cornerRadius(12)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        }
        .padding(.horizontal)
    }
}

struct RecordingsListView: View {
    var body: some View {
        NavigationView {
            List {
                ForEach(1...10, id: \\.self) { index in
                    RecordingRow(number: index)
                }
            }
            .navigationTitle("My Recordings")
        }
    }
}

struct RecordingRow: View {
    let number: Int

    var body: some View {
        HStack {
            Image(systemName: "waveform.circle.fill")
                .font(.system(size: 40))
                .foregroundColor(Color(hex: "667eea"))

            VStack(alignment: .leading, spacing: 4) {
                Text("Recording \\(number)")
                    .font(.headline)

                Text("2 days ago • 1:23")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Button(action: {}) {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Color(hex: "667eea"))
            }
        }
        .padding(.vertical, 8)
    }
}

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @AppStorage("hasPremium") private var hasPremium = false

    var body: some View {
        NavigationView {
            List {
                // Profile section
                Section {
                    HStack(spacing: 16) {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(authViewModel.currentUser?.name.prefix(1).uppercased() ?? "U")
                                    .font(.title)
                                    .foregroundColor(.white)
                            )

                        VStack(alignment: .leading, spacing: 4) {
                            Text(authViewModel.currentUser?.name ?? "User")
                                .font(.headline)

                            HStack(spacing: 4) {
                                if hasPremium {
                                    Image(systemName: "crown.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                    Text("Premium Member")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                } else {
                                    Text(authViewModel.currentUser?.email ?? "")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 8)
                }

                // Settings section
                Section("Settings") {
                    NavigationLink(destination: Text("Notifications")) {
                        Label("Notifications", systemImage: "bell.fill")
                    }

                    NavigationLink(destination: Text("Privacy")) {
                        Label("Privacy", systemImage: "lock.fill")
                    }

                    NavigationLink(destination: Text("Help")) {
                        Label("Help & Support", systemImage: "questionmark.circle.fill")
                    }
                }

                // Subscription section
                if !hasPremium {
                    Section {
                        Button(action: {
                            hasPremium = false
                        }) {
                            HStack {
                                Label("Upgrade to Premium", systemImage: "crown.fill")
                                    .foregroundColor(Color(hex: "667eea"))
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.secondary)
                                    .font(.caption)
                            }
                        }
                    }
                }

                // Sign out
                Section {
                    Button(action: {
                        authViewModel.signOut()
                    }) {
                        Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
        .environmentObject(StoreKitManager())
}
