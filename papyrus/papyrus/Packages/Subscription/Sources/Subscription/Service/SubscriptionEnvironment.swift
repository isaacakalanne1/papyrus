//
//  SubscriptionEnvironment.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Settings

public protocol SubscriptionEnvironmentProtocol: Sendable {
    func loadProduct() async throws -> SubscriptionProduct
    func purchaseSubscription() async throws -> PurchaseOutcome
    func checkSubscriptionStatus() async -> Bool
    func loadSubscriptionOnInit() async
}

public struct SubscriptionEnvironment: SubscriptionEnvironmentProtocol {
    private let service: SubscriptionServiceProtocol
    private let settingsEnvironment: SettingsEnvironmentProtocol

    public init(
        service: SubscriptionServiceProtocol = SubscriptionService(),
        settingsEnvironment: SettingsEnvironmentProtocol
    ) {
        self.service = service
        self.settingsEnvironment = settingsEnvironment
    }

    public func loadProduct() async throws -> SubscriptionProduct {
        try await service.loadProduct()
    }

    public func purchaseSubscription() async throws -> PurchaseOutcome {
        let outcome = try await service.purchase()
        if outcome == .purchased {
            await saveInSettings(isSubscribed: true)
        }
        return outcome
    }

    public func checkSubscriptionStatus() async -> Bool {
        let isSubscribed = await service.isSubscribed()
        await saveInSettings(isSubscribed: isSubscribed)
        return isSubscribed
    }

    public func loadSubscriptionOnInit() async {
        _ = await checkSubscriptionStatus()
        await service.startTransactionListener()
    }

    private func saveInSettings(isSubscribed: Bool) async {
        do {
            var settings = try await settingsEnvironment.loadSettings()
            settings.isSubscribed = isSubscribed
            try await settingsEnvironment.saveSettings(settings)
        } catch {
            print("Failed to update subscription status in settings: \(error)")
        }
    }
}
