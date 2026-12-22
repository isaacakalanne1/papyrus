//
//  papyrusApp.swift
//  papyrus
//
//  Created by Isaac Akalanne on 26/09/2025.
//

import FirebaseCore
import Reader
import Settings
import Subscription
import SwiftUI
import TextGeneration
import UIKit

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _: UIApplication,
        didFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        #if DEBUG
            if UITesting.isEnabled { return true }
        #endif
        FirebaseApp.configure()
        return true
    }
}

@main
struct papyrusApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate

    let environment: ReaderEnvironmentProtocol
    let settingsEnvironment: SettingsEnvironmentProtocol
    let subscriptionEnvironment: SubscriptionEnvironmentProtocol

    init() {
        #if DEBUG
            if UITesting.isEnabled {
                environment = UITesting.makeReaderEnvironment()
                settingsEnvironment = environment.settingsEnvironment
                subscriptionEnvironment = environment.subscriptionEnvironment
                return
            }
        #endif

        // Create settings environment
        settingsEnvironment = SettingsEnvironment()

        // Create subscription environment
        subscriptionEnvironment = SubscriptionEnvironment(settingsEnvironment: settingsEnvironment)

        // Create text generation and reader environments
        let textGenerationEnvironment = TextGenerationEnvironment()
        environment = ReaderEnvironment(
            textGenerationEnvironment: textGenerationEnvironment,
            settingsEnvironment: settingsEnvironment,
            subscriptionEnvironment: subscriptionEnvironment
        )
    }

    var body: some Scene {
        WindowGroup {
            ReaderRootView(environment: environment)
                .onAppear {
                    UIApplication.shared.isIdleTimerDisabled = true
                }
        }
    }
}
