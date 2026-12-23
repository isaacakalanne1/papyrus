//
//  SubscriptionService.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import StoreKit
import UIKit

public protocol SubscriptionServiceProtocol: Sendable {
    func loadProduct() async throws -> SubscriptionProduct
    func purchase() async throws -> PurchaseOutcome
    func isSubscribed() async -> Bool
    func startTransactionListener() async
}

@MainActor
public final class SubscriptionService: SubscriptionServiceProtocol {
    private let productId = "com.papyrus.monthly.subscription"
    private var product: Product?

    public nonisolated init() {}

    public func loadProduct() async throws -> SubscriptionProduct {
        try await SubscriptionProduct(displayPrice: storeKitProduct().displayPrice)
    }

    public func purchase() async throws -> PurchaseOutcome {
        let product = try await storeKitProduct()

        switch try await confirmPurchase(of: product) {
        case let .success(result):
            guard case let .verified(transaction) = result else {
                throw SubscriptionError.verificationFailed
            }
            await transaction.finish()
            return .purchased
        case .pending:
            return .pending
        case .userCancelled:
            return .cancelled
        @unknown default:
            return .cancelled
        }
    }

    public func isSubscribed() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case let .verified(transaction) = result, transaction.productID == productId {
                return true
            }
        }
        return false
    }

    public func startTransactionListener() async {
        for await result in Transaction.updates {
            if case let .verified(transaction) = result {
                await transaction.finish()
            }
        }
    }

    // MARK: - Private

    private func storeKitProduct() async throws -> Product {
        if let product { return product }
        guard let loaded = try await Product.products(for: [productId]).first else {
            throw SubscriptionError.productNotFound
        }
        product = loaded
        return loaded
    }

    private func confirmPurchase(of product: Product) async throws -> Product.PurchaseResult {
        let activeScene = UIApplication.shared.connectedScenes.first { $0.activationState == .foregroundActive }
        guard let activeScene else { return try await product.purchase() }
        return try await product.purchase(confirmIn: activeScene)
    }
}
