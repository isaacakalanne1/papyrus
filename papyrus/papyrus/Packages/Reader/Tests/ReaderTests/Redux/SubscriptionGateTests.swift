//
//  SubscriptionGateTests.swift
//  ReaderTests
//

@testable import Reader
import SubscriptionMocks
import Testing

struct SubscriptionGateTests {
    private let environment = MockSubscriptionEnvironment()

    @Test
    func withinFreeLimit_allowsActionWithoutCheckingSubscription() async {
        let result = await SubscriptionGate(environment: environment).allow(.beginCreateSequel, isWithinFreeLimit: true)

        #expect(result == .beginCreateSequel)
        #expect(environment.checkSubscriptionStatusCallCount == 0)
    }

    @Test(arguments: [
        (true, ReaderAction.beginCreateSequel),
        (false, .setShowSubscriptionSheet(true)),
    ])
    func overFreeLimit_allowsActionOnlyWhenSubscribed(isSubscribed: Bool, expected: ReaderAction) async {
        environment.checkSubscriptionStatusReturnValue = isSubscribed

        let result = await SubscriptionGate(environment: environment).allow(.beginCreateSequel, isWithinFreeLimit: false)

        #expect(result == expected)
        #expect(environment.checkSubscriptionStatusCallCount == 1)
    }
}
