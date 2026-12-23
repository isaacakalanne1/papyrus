//
//  SubscriptionState.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

public struct SubscriptionState: Equatable, Sendable {
    public var isSubscribed: Bool
    public var isLoadingProduct: Bool
    public var isPurchasing: Bool
    public var product: SubscriptionProduct?
    public var error: String?

    public init(
        isSubscribed: Bool = false,
        isLoadingProduct: Bool = false,
        isPurchasing: Bool = false,
        product: SubscriptionProduct? = nil,
        error: String? = nil
    ) {
        self.isSubscribed = isSubscribed
        self.isLoadingProduct = isLoadingProduct
        self.isPurchasing = isPurchasing
        self.product = product
        self.error = error
    }
}
