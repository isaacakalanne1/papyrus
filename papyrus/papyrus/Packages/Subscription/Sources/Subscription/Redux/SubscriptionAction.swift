//
//  SubscriptionAction.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

public enum SubscriptionAction: Equatable, Sendable {
    case loadProduct
    case productLoaded(SubscriptionProduct)
    case productLoadFailed(String)

    case purchaseSubscription
    case purchaseFinished(PurchaseOutcome)
    case purchaseFailed(String)

    case checkSubscriptionStatus
    case subscriptionStatusUpdated(isSubscribed: Bool)

    case clearError
}
