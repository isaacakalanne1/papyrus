//
//  SubscriptionMiddlewareTests.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Subscription
import SubscriptionMocks
import Testing

@MainActor
struct SubscriptionMiddlewareTests {
    private let environment = MockSubscriptionEnvironment()
    private let error = SubscriptionError.productNotFound

    private func result(of action: SubscriptionAction) async -> SubscriptionAction? {
        await subscriptionMiddleware(SubscriptionState(), action, environment)
    }

    @Test
    func loadProduct_success() async {
        #expect(await result(of: .loadProduct) == .productLoaded(.arrange))
    }

    @Test
    func loadProduct_failure_showsReadableMessage() async {
        environment.loadProductResult = .failure(error)

        #expect(await result(of: .loadProduct)
            == .productLoadFailed("The subscription isn't available right now. Please try again later."))
    }

    @Test(arguments: [PurchaseOutcome.purchased, .cancelled, .pending])
    func purchaseSubscription_passesOnOutcome(outcome: PurchaseOutcome) async {
        environment.purchaseSubscriptionResult = .success(outcome)

        #expect(await result(of: .purchaseSubscription) == .purchaseFinished(outcome))
    }

    @Test
    func purchaseSubscription_failure() async {
        environment.purchaseSubscriptionResult = .failure(error)

        #expect(await result(of: .purchaseSubscription) == .purchaseFailed(error.localizedDescription))
    }

    @Test(arguments: [true, false])
    func checkSubscriptionStatus(isSubscribed: Bool) async {
        environment.checkSubscriptionStatusReturnValue = isSubscribed

        #expect(await result(of: .checkSubscriptionStatus) == .subscriptionStatusUpdated(isSubscribed: isSubscribed))
    }

    @Test(arguments: [
        .productLoaded(.arrange),
        .productLoadFailed("Error"),
        .purchaseFinished(.purchased),
        .purchaseFailed("Error"),
        .subscriptionStatusUpdated(isSubscribed: true),
        .clearError,
    ] as [SubscriptionAction])
    func finishedActions_doNothingMore(action: SubscriptionAction) async {
        #expect(await result(of: action) == nil)
    }
}
