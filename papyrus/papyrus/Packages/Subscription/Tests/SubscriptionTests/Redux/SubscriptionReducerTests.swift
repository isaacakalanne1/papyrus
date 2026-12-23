//
//  SubscriptionReducerTests.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Subscription
import SubscriptionMocks
import Testing

@MainActor
struct SubscriptionReducerTests {
    // MARK: - Product

    @Test
    func loadProduct_startsLoadingAndClearsError() {
        let state = SubscriptionState(error: "Previous error")

        #expect(subscriptionReducer(state, .loadProduct) == SubscriptionState(isLoadingProduct: true))
    }

    @Test
    func productLoaded_storesProduct() {
        let state = SubscriptionState(isLoadingProduct: true)

        #expect(subscriptionReducer(state, .productLoaded(.arrange)) == SubscriptionState(product: .arrange))
    }

    @Test
    func productLoadFailed_showsError() {
        let state = SubscriptionState(isLoadingProduct: true)

        #expect(subscriptionReducer(state, .productLoadFailed("Offline")) == SubscriptionState(error: "Offline"))
    }

    // MARK: - Purchase

    @Test
    func purchaseSubscription_showsProgressAndClearsError() {
        let state = SubscriptionState(error: "Previous error")

        #expect(subscriptionReducer(state, .purchaseSubscription) == SubscriptionState(isPurchasing: true))
    }

    @Test(arguments: [
        .loadProduct,
        .productLoaded(.arrange),
        .productLoadFailed("Offline"),
        .checkSubscriptionStatus,
        .subscriptionStatusUpdated(isSubscribed: false),
        .clearError,
    ] as [SubscriptionAction])
    func otherActions_doNotEndPurchase(action: SubscriptionAction) {
        #expect(subscriptionReducer(SubscriptionState(isPurchasing: true), action).isPurchasing)
    }

    @Test(arguments: [
        (.purchased, SubscriptionState(isSubscribed: true)),
        (.cancelled, SubscriptionState()),
        (.pending, SubscriptionState(error: "Your purchase is waiting for approval.")),
    ] as [(PurchaseOutcome, SubscriptionState)])
    func purchaseFinished(outcome: PurchaseOutcome, expected: SubscriptionState) {
        #expect(subscriptionReducer(SubscriptionState(isPurchasing: true), .purchaseFinished(outcome)) == expected)
    }

    @Test
    func purchaseFailed_showsError() {
        let state = SubscriptionState(isPurchasing: true)

        #expect(subscriptionReducer(state, .purchaseFailed("Declined")) == SubscriptionState(error: "Declined"))
    }

    // MARK: - Status

    @Test(arguments: [true, false])
    func subscriptionStatusUpdated(isSubscribed: Bool) {
        let state = SubscriptionState(isSubscribed: !isSubscribed)

        let newState = subscriptionReducer(state, .subscriptionStatusUpdated(isSubscribed: isSubscribed))

        #expect(newState == SubscriptionState(isSubscribed: isSubscribed))
    }

    // MARK: - Error

    @Test
    func clearError() {
        #expect(subscriptionReducer(SubscriptionState(error: "Some error"), .clearError) == SubscriptionState())
    }
}
