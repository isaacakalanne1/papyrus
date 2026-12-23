//
//  SubscriptionEnvironmentTests.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Settings
import SettingsMocks
import Subscription
import SubscriptionMocks
import Testing

struct SubscriptionEnvironmentTests {
    private let service = MockSubscriptionService()
    private let settings = MockSettingsEnvironment()
    private let environment: SubscriptionEnvironment

    init() {
        settings.loadSettingsReturnValue = SettingsState()
        environment = SubscriptionEnvironment(service: service, settingsEnvironment: settings)
    }

    // MARK: - Product

    @Test
    func loadProduct_returnsProduct() async throws {
        #expect(try await environment.loadProduct() == .arrange)
    }

    // MARK: - Purchase

    @Test
    func purchase_completed_savesSubscription() async throws {
        service.purchaseResult = .success(.purchased)

        #expect(try await environment.purchaseSubscription() == .purchased)
        #expect(settings.saveSettingsCalledWith?.isSubscribed == true)
    }

    @Test(arguments: [PurchaseOutcome.cancelled, .pending])
    func purchase_notCompleted_leavesSettingsAlone(outcome: PurchaseOutcome) async throws {
        service.purchaseResult = .success(outcome)

        #expect(try await environment.purchaseSubscription() == outcome)
        #expect(!settings.saveSettingsCalled)
    }

    @Test
    func purchase_failed_passesOnErrorAndLeavesSettingsAlone() async {
        service.purchaseResult = .failure(SubscriptionError.verificationFailed)

        await #expect(throws: SubscriptionError.verificationFailed) {
            try await environment.purchaseSubscription()
        }
        #expect(!settings.saveSettingsCalled)
    }

    // MARK: - Status

    @Test(arguments: [true, false])
    func checkSubscriptionStatus_savesAndReturnsStatus(isSubscribed: Bool) async {
        service.isSubscribedReturnValue = isSubscribed
        settings.loadSettingsReturnValue = SettingsState(isSubscribed: !isSubscribed)

        #expect(await environment.checkSubscriptionStatus() == isSubscribed)
        #expect(settings.saveSettingsCalledWith?.isSubscribed == isSubscribed)
    }

    @Test
    func checkSubscriptionStatus_settingsUnavailable_stillReturnsStatus() async {
        service.isSubscribedReturnValue = true
        settings.loadSettingsError = SettingsTestError("Load failed")

        #expect(await environment.checkSubscriptionStatus())
        #expect(!settings.saveSettingsCalled)
    }

    // MARK: - App launch

    @Test
    func loadSubscriptionOnInit_savesStatusAndListensForTransactions() async {
        service.isSubscribedReturnValue = true

        await environment.loadSubscriptionOnInit()

        #expect(settings.saveSettingsCalledWith?.isSubscribed == true)
        #expect(service.startTransactionListenerCallCount == 1)
    }
}
