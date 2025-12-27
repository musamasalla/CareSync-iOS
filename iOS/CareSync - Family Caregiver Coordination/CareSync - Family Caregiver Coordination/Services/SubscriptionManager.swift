//
//  SubscriptionManager.swift
//  CareSync - Family Caregiver Coordination
//
//  Created by CareSync Team on 2025/12/27.
//

import Foundation
import Combine
import StoreKit

/// Manages premium subscriptions and free tier limits
@MainActor
class SubscriptionManager: ObservableObject {
    static let shared = SubscriptionManager()
    
    // Product IDs
    static let monthlyProductId = "com.caresync.premium.monthly"
    static let yearlyProductId = "com.caresync.premium.yearly"
    
    @Published var products: [Product] = []
    @Published var purchasedProductIds: Set<String> = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Trial
    @Published var isTrialActive: Bool = false
    @Published var trialDaysRemaining: Int = 0
    @Published var trialEndDate: Date?
    
    var isPremium: Bool {
        !purchasedProductIds.isEmpty || isTrialActive
    }
    
    private var updateListenerTask: Task<Void, Error>?
    
    private init() {
        updateListenerTask = listenForTransactions()
        checkTrialStatus()
        
        Task {
            await loadProducts()
            await updatePurchasedProducts()
        }
    }
    
    deinit {
        updateListenerTask?.cancel()
    }
    
    // MARK: - Trial Management
    
    func startTrial() {
        let now = Date()
        UserDefaults.standard.set(now, forKey: "trialStartDate")
        checkTrialStatus()
    }
    
    func checkTrialStatus() {
        guard let trialStartDate = UserDefaults.standard.object(forKey: "trialStartDate") as? Date else {
            isTrialActive = false
            trialDaysRemaining = 0
            return
        }
        
        let trialDuration = 14 // 14 days
        let endDate = Calendar.current.date(byAdding: .day, value: trialDuration, to: trialStartDate) ?? Date()
        let now = Date()
        
        if now < endDate {
            isTrialActive = true
            trialEndDate = endDate
            trialDaysRemaining = Calendar.current.dateComponents([.day], from: now, to: endDate).day ?? 0
        } else {
            isTrialActive = false
            trialDaysRemaining = 0
        }
    }
    
    // MARK: - Products
    
    func loadProducts() async {
        isLoading = true
        
        do {
            let productIds = [Self.monthlyProductId, Self.yearlyProductId]
            products = try await Product.products(for: productIds)
            products.sort { $0.price < $1.price }
        } catch {
            print("Failed to load products: \(error)")
            errorMessage = "Unable to load subscription options"
        }
        
        isLoading = false
    }
    
    // MARK: - Purchase
    
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        isLoading = true
        defer { isLoading = false }
        
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await updatePurchasedProducts()
            return transaction
            
        case .userCancelled:
            return nil
            
        case .pending:
            errorMessage = "Purchase is pending approval"
            return nil
            
        @unknown default:
            return nil
        }
    }
    
    // MARK: - Restore
    
    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await AppStore.sync()
            await updatePurchasedProducts()
        } catch {
            print("Failed to restore purchases: \(error)")
            errorMessage = "Unable to restore purchases"
        }
    }
    
    // MARK: - Transaction Handling
    
    private func listenForTransactions() -> Task<Void, Error> {
        return Task.detached { [weak self] in
            for await result in StoreKit.Transaction.updates {
                await MainActor.run {
                    do {
                        let transaction = try self?.checkVerifiedSync(result)
                        Task {
                            await self?.updatePurchasedProducts()
                            await transaction?.finish()
                        }
                    } catch {
                        print("Transaction failed verification: \(error)")
                    }
                }
            }
        }
    }
    
    private nonisolated func checkVerifiedSync<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
    
    private func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try checkVerified(result)
                purchased.insert(transaction.productID)
            } catch {
                print("Failed to verify transaction: \(error)")
            }
        }
        
        purchasedProductIds = purchased
    }
    
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
    
    // MARK: - Free Tier Limits
    
    var maxCareRecipients: Int {
        isPremium ? 999 : 1
    }
    
    var maxCareCircleMembers: Int {
        isPremium ? 999 : 3
    }
    
    var visibleCalendarDays: Int {
        isPremium ? 365 : 7
    }
    
    var historyDaysLimit: Int {
        isPremium ? 999 : 30
    }
    
    var canAccessMedicationAlerts: Bool {
        isPremium
    }
    
    var canAccessVitalTracking: Bool {
        isPremium
    }
    
    var canAccessReports: Bool {
        isPremium
    }
    
    var canAccessGroupChat: Bool {
        isPremium
    }
    
    var canAccessPhotoDocumentation: Bool {
        isPremium
    }
    
    var canExportPDF: Bool {
        isPremium
    }
    
    // MARK: - Pricing Display
    
    var monthlyPrice: String {
        products.first { $0.id == Self.monthlyProductId }?.displayPrice ?? "$9.99/mo"
    }
    
    var yearlyPrice: String {
        products.first { $0.id == Self.yearlyProductId }?.displayPrice ?? "$99.99/yr"
    }
    
    var yearlySavings: String {
        guard let monthly = products.first(where: { $0.id == Self.monthlyProductId }),
              let yearly = products.first(where: { $0.id == Self.yearlyProductId }) else {
            return "Save $20"
        }
        
        let monthlyCost = monthly.price * 12
        let savings = monthlyCost - yearly.price
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = yearly.priceFormatStyle.locale
        
        if let savingsString = formatter.string(from: savings as NSDecimalNumber) {
            return "Save \(savingsString)"
        }
        return "Save $20"
    }
}

// MARK: - Errors

enum StoreError: Error {
    case failedVerification
    case purchaseFailed
}

// MARK: - Feature Gating View

import SwiftUI

struct PremiumFeatureGate<Content: View>: View {
    @EnvironmentObject var subscriptionManager: SubscriptionManager
    let feature: String
    let content: Content
    let onUpgrade: () -> Void
    
    init(feature: String, onUpgrade: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.feature = feature
        self.onUpgrade = onUpgrade
        self.content = content()
    }
    
    var body: some View {
        if subscriptionManager.isPremium {
            content
        } else {
            VStack(spacing: CSSpacing.lg) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.csTextTertiary)
                
                Text("Premium Feature")
                    .font(.csHeadingMedium)
                    .foregroundColor(.csTextPrimary)
                
                Text("\(feature) is available with CareSync Premium")
                    .font(.csBodyMedium)
                    .foregroundColor(.csTextSecondary)
                    .multilineTextAlignment(.center)
                
                Button("Upgrade to Premium") {
                    onUpgrade()
                }
                .buttonStyle(CSPrimaryButtonStyle())
                .frame(width: 200)
            }
            .padding(CSSpacing.xl)
        }
    }
}
