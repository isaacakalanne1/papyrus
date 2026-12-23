//
//  MockSubscriptionService.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Subscription

public class MockSubscriptionService: SubscriptionServiceProtocol, @unchecked Sendable {
    public var loadProductResult: Result<SubscriptionProduct, Error> = .success(.arrange)
    public var purchaseResult: Result<PurchaseOutcome, Error> = .success(.purchased)
    public var isSubscribedReturnValue = false
    public var startTransactionListenerCallCount = 0

    public init() {}

    public func loadProduct() async throws -> SubscriptionProduct {
        try loadProductResult.get()
    }

    public func purchase() async throws -> PurchaseOutcome {
        try purchaseResult.get()
    }

    public func isSubscribed() async -> Bool {
        isSubscribedReturnValue
    }

    public func startTransactionListener() async {
        startTransactionListenerCallCount += 1
    }
}
