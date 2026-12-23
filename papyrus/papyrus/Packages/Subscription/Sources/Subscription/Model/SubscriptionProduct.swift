//
//  SubscriptionProduct.swift
//  Subscription
//

public struct SubscriptionProduct: Equatable, Sendable {
    public let displayPrice: String

    public init(displayPrice: String) {
        self.displayPrice = displayPrice
    }
}
