//
//  SubscriptionReducer.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import ReduxKit

@MainActor
public let subscriptionReducer: Reducer<SubscriptionState, SubscriptionAction> = { state, action in
    var newState = state

    switch action {
    case .loadProduct:
        newState.isLoadingProduct = true
        newState.error = nil

    case let .productLoaded(product):
        newState.isLoadingProduct = false
        newState.product = product

    case let .productLoadFailed(error):
        newState.isLoadingProduct = false
        newState.error = error

    case .purchaseSubscription:
        newState.isPurchasing = true
        newState.error = nil

    case let .purchaseFinished(outcome):
        newState.isPurchasing = false
        switch outcome {
        case .purchased: newState.isSubscribed = true
        case .pending: newState.error = "Your purchase is waiting for approval."
        case .cancelled: break
        }

    case let .purchaseFailed(error):
        newState.isPurchasing = false
        newState.error = error

    case let .subscriptionStatusUpdated(isSubscribed):
        newState.isSubscribed = isSubscribed

    case .clearError:
        newState.error = nil

    case .checkSubscriptionStatus:
        break
    }

    return newState
}
