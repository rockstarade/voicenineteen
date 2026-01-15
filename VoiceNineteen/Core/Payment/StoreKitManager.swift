//
//  StoreKitManager.swift
//  VoiceNineteen
//
//  StoreKit 2 integration for in-app purchases
//

import StoreKit
import SwiftUI

class StoreKitManager: ObservableObject {
    @Published var products: [Product] = []
    @Published var purchasedProductIDs = Set<String>()
    @Published var isLoading = false

    // Product IDs - IMPORTANT: These need to be configured in App Store Connect
    private let productIDs = [
        "com.voicenineteen.weekly",
        "com.voicenineteen.monthly",
        "com.voicenineteen.yearly"
    ]

    private var updateListenerTask: Task<Void, Error>?

    init() {
        // Start listening for transaction updates
        updateListenerTask = listenForTransactions()
    }

    deinit {
        updateListenerTask?.cancel()
    }

    // Load products from App Store
    func loadProducts() async {
        do {
            await MainActor.run { isLoading = true }

            // Fetch products from App Store
            let storeProducts = try await Product.products(for: productIDs)

            await MainActor.run {
                self.products = storeProducts.sorted(by: { $0.price < $1.price })
                self.isLoading = false
            }

            // Check for existing subscriptions
            await updatePurchasedProducts()

        } catch {
            print("Failed to load products: \\(error)")
            await MainActor.run { isLoading = false }
        }
    }

    // Purchase a product
    func purchase(_ product: Product) async throws -> Transaction? {
        // Start purchase
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            // Verify the transaction
            let transaction = try checkVerified(verification)

            // Update purchased products
            await updatePurchasedProducts()

            // Finish the transaction
            await transaction.finish()

            return transaction

        case .userCancelled:
            return nil

        case .pending:
            return nil

        @unknown default:
            return nil
        }
    }

    // Restore purchases
    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            print("Failed to restore purchases: \\(error)")
        }
    }

    // Check if user has active subscription
    func hasPremium() async -> Bool {
        await updatePurchasedProducts()
        return !purchasedProductIDs.isEmpty
    }

    // MARK: - Private Methods

    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached {
            for await result in Transaction.updates {
                do {
                    let transaction = try self.checkVerified(result)
                    await self.updatePurchasedProducts()
                    await transaction.finish()
                } catch {
                    print("Transaction verification failed: \\(error)")
                }
            }
        }
    }

    private func updatePurchasedProducts() async {
        var purchasedIDs = Set<String>()

        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)

                // Check if transaction is still valid (for subscriptions)
                if transaction.revocationDate == nil {
                    purchasedIDs.insert(transaction.productID)
                }
            } catch {
                print("Failed to verify transaction: \\(error)")
            }
        }

        await MainActor.run {
            self.purchasedProductIDs = purchasedIDs

            // Update app storage
            UserDefaults.standard.set(!purchasedIDs.isEmpty, forKey: "hasPremium")
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}

// Product extension for display helpers
extension Product {
    var displayPrice: String {
        return self.displayPrice
    }

    var subscriptionPeriod: String {
        guard let subscription = self.subscription else { return "" }

        let unit = subscription.subscriptionPeriod.unit
        let value = subscription.subscriptionPeriod.value

        switch unit {
        case .day:
            return value == 1 ? "day" : "\\(value) days"
        case .week:
            return value == 1 ? "week" : "\\(value) weeks"
        case .month:
            return value == 1 ? "month" : "\\(value) months"
        case .year:
            return value == 1 ? "year" : "\\(value) years"
        @unknown default:
            return ""
        }
    }

    var pricePerWeek: String? {
        guard let subscription = self.subscription else { return nil }

        let period = subscription.subscriptionPeriod
        let weeksInPeriod: Decimal

        switch period.unit {
        case .day:
            weeksInPeriod = Decimal(period.value) / 7
        case .week:
            weeksInPeriod = Decimal(period.value)
        case .month:
            weeksInPeriod = Decimal(period.value) * 4.33
        case .year:
            weeksInPeriod = Decimal(period.value) * 52
        @unknown default:
            return nil
        }

        let pricePerWeek = self.price / weeksInPeriod
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = self.priceFormatStyle.locale

        return formatter.string(from: pricePerWeek as NSDecimalNumber)
    }
}
