//
//  SubscriptionGate.swift
//  Reader
//

import Subscription

struct SubscriptionGate {
    let environment: SubscriptionEnvironmentProtocol

    func allow(_ action: ReaderAction, isWithinFreeLimit: Bool) async -> ReaderAction {
        if isWithinFreeLimit { return action }
        let isSubscribed = await environment.checkSubscriptionStatus()
        return isSubscribed ? action : .setShowSubscriptionSheet(true)
    }
}
