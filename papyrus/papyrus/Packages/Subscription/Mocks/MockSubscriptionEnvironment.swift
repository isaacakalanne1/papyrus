//
//  MockSubscriptionEnvironment.swift
//  Subscription
//
//  Created by Isaac Akalanne on 03/10/2025.
//

import Subscription

public class MockSubscriptionEnvironment: SubscriptionEnvironmentProtocol, @unchecked Sendable {
    public var loadProductResult: Result<SubscriptionProduct, Error> = .success(.arrange)
    public var purchaseSubscriptionResult: Result<PurchaseOutcome, Error> = .success(.purchased)

    public var checkSubscriptionStatusReturnValue = false
    public var checkSubscriptionStatusCallCount = 0

    public var loadSubscriptionOnInitCalled = false
    public var loadSubscriptionOnInitCallCount = 0

    public init() {}

    public func loadProduct() async throws -> SubscriptionProduct {
        try loadProductResult.get()
    }

    public func purchaseSubscription() async throws -> PurchaseOutcome {
        try purchaseSubscriptionResult.get()
    }

    public func checkSubscriptionStatus() async -> Bool {
        checkSubscriptionStatusCallCount += 1
        return checkSubscriptionStatusReturnValue
    }

    public func loadSubscriptionOnInit() async {
        loadSubscriptionOnInitCalled = true
        loadSubscriptionOnInitCallCount += 1
    }
}

// MARK: - Test Error

public struct SubscriptionTestError: Error, Equatable {
    public let message: String

    public init(_ message: String = "Subscription test error") {
        self.message = message
    }
}
