//
//  PaywallView.swift
//  VoiceNineteen
//
//  Paywall screen (like Umax - show value before payment)
//

import SwiftUI
import StoreKit

struct PaywallView: View {
    @EnvironmentObject var storeKitManager: StoreKitManager
    @AppStorage("hasPremium") private var hasPremium = false

    @State private var selectedProduct: Product?
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var isPurchasing = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color(hex: "667eea"), Color(hex: "764ba2")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.yellow)
                            .padding(.top, 60)

                        Text("Unlock Premium")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)

                        Text("Get unlimited access to all features")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 32)

                    // Blurred results preview (like Umax)
                    BlurredResultsCard()
                        .padding(.horizontal, 32)

                    // Premium features
                    VStack(spacing: 16) {
                        FeatureRow(
                            icon: "waveform",
                            title: "Advanced Voice Analysis",
                            description: "AI-powered insights"
                        )

                        FeatureRow(
                            icon: "chart.line.uptrend.xyaxis",
                            title: "Progress Tracking",
                            description: "Monitor your improvement"
                        )

                        FeatureRow(
                            icon: "person.2.fill",
                            title: "Voice Comparison",
                            description: "Compare with others"
                        )

                        FeatureRow(
                            icon: "arrow.down.circle.fill",
                            title: "Export Recordings",
                            description: "Download your recordings"
                        )

                        FeatureRow(
                            icon: "sparkles",
                            title: "Premium Effects",
                            description: "Exclusive voice effects"
                        )

                        FeatureRow(
                            icon: "infinity",
                            title: "Unlimited Recordings",
                            description: "Record as much as you want"
                        )
                    }
                    .padding(.horizontal, 32)

                    // Subscription options
                    if storeKitManager.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .padding()
                    } else {
                        VStack(spacing: 12) {
                            ForEach(storeKitManager.products) { product in
                                SubscriptionOptionCard(
                                    product: product,
                                    isSelected: selectedProduct?.id == product.id,
                                    onSelect: {
                                        selectedProduct = product
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, 32)
                    }

                    // Purchase button
                    Button {
                        Task {
                            await purchaseSelected()
                        }
                    } label: {
                        HStack {
                            if isPurchasing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: Color(hex: "667eea")))
                            } else {
                                Text("Start Free Trial")
                                    .fontWeight(.bold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(Color.white)
                        .foregroundColor(Color(hex: "667eea"))
                        .cornerRadius(16)
                    }
                    .disabled(selectedProduct == nil || isPurchasing)
                    .padding(.horizontal, 32)

                    // Restore purchases button
                    Button {
                        Task {
                            await storeKitManager.restorePurchases()
                            if await storeKitManager.hasPremium() {
                                hasPremium = true
                            }
                        }
                    } label: {
                        Text("Restore Purchases")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }

                    // Fine print
                    VStack(spacing: 8) {
                        Text("• Cancel anytime")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))

                        Text("Subscriptions auto-renew unless cancelled 24h before period ends")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, 48)
                    .padding(.bottom, 40)
                }
            }
        }
        .alert("Purchase Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Pre-select the middle option (monthly) if available
            if selectedProduct == nil && storeKitManager.products.count > 1 {
                selectedProduct = storeKitManager.products[1]
            } else if selectedProduct == nil && !storeKitManager.products.isEmpty {
                selectedProduct = storeKitManager.products.first
            }
        }
    }

    private func purchaseSelected() async {
        guard let product = selectedProduct else { return }

        isPurchasing = true

        do {
            if let transaction = try await storeKitManager.purchase(product) {
                // Purchase successful
                hasPremium = true
            }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }

        isPurchasing = false
    }
}

struct BlurredResultsCard: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Your Voice Analysis")
                .font(.headline)
                .foregroundColor(.white)

            ZStack {
                // Mock results
                VStack(spacing: 12) {
                    HStack {
                        Text("Voice Clarity")
                        Spacer()
                        Text("92%")
                    }
                    ProgressView(value: 0.92)

                    HStack {
                        Text("Pitch Range")
                        Spacer()
                        Text("87%")
                    }
                    ProgressView(value: 0.87)

                    HStack {
                        Text("Tone Quality")
                        Spacer()
                        Text("95%")
                    }
                    ProgressView(value: 0.95)
                }
                .font(.subheadline)
                .foregroundColor(.white)
                .padding()

                // Blur overlay
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .blur(radius: 10)

                // Lock icon
                VStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.white)

                    Text("Unlock to see results")
                        .font(.headline)
                        .foregroundColor(.white)
                }
            }
            .frame(height: 150)
            .background(Color.white.opacity(0.15))
            .cornerRadius(16)
        }
    }
}

struct SubscriptionOptionCard: View {
    let product: Product
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(product.displayName)
                            .font(.headline)
                            .foregroundColor(.white)

                        if product.displayName.contains("Year") {
                            Text("BEST VALUE")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.yellow)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.yellow.opacity(0.2))
                                .cornerRadius(8)
                        }
                    }

                    if let pricePerWeek = product.pricePerWeek {
                        Text("\\(pricePerWeek)/week")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(product.displayPrice)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("per \\(product.subscriptionPeriod)")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            .padding()
            .background(isSelected ? Color.white.opacity(0.3) : Color.white.opacity(0.15))
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 2)
            )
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

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)

                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
            }

            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.system(size: 20))
        }
    }
}

#Preview {
    PaywallView()
        .environmentObject(StoreKitManager())
}
