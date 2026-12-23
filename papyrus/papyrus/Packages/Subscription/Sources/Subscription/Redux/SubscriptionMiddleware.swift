//
//  SubscriptionMiddleware.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Foundation
import ReduxKit

@MainActor
public let subscriptionMiddleware: Middleware<SubscriptionState, SubscriptionAction, SubscriptionEnvironmentProtocol> = { _, action, environment in
    switch action {
    case .loadProduct:
        do {
            return try await .productLoaded(environment.loadProduct())
        } catch {
            return .productLoadFailed(error.localizedDescription)
        }

    case .purchaseSubscription:
        do {
            return try await .purchaseFinished(environment.purchaseSubscription())
        } catch {
            return .purchaseFailed(error.localizedDescription)
        }

    case .checkSubscriptionStatus:
        return await .subscriptionStatusUpdated(isSubscribed: environment.checkSubscriptionStatus())

    case .productLoaded,
         .productLoadFailed,
         .purchaseFinished,
         .purchaseFailed,
         .subscriptionStatusUpdated,
         .clearError:
        return nil
    }
}
