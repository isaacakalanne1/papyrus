//
//  SubscriptionView.swift
//  Subscription
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import PapyrusStyleKit
import SwiftUI

public struct SubscriptionView: View {
    @EnvironmentObject var store: SubscriptionStore
    @Environment(\.papyrusColorScheme) private var colorScheme
    let fontName: String

    private var state: SubscriptionState {
        store.state
    }

    public init(fontName: String = "Georgia") {
        self.fontName = fontName
    }

    public var body: some View {
        VStack(spacing: 0) {
            headerSection

            ScrollView {
                VStack(spacing: 24) {
                    if state.isLoadingProduct, state.product == nil {
                        loadingView
                    } else if state.isSubscribed {
                        ActiveSubscriptionView(fontName: fontName)
                    } else {
                        SubscriptionOfferView(fontName: fontName)
                    }

                    if let error = state.error {
                        SubscriptionErrorView(message: error, fontName: fontName)
                    }
                }
                .padding(20)
            }
        }
        .background(PapyrusColor.background.color(in: colorScheme))
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Premium")
                .font(.custom(fontName, size: 24))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
                .accessibilityIdentifier("subscription.title")

            Divider()
                .background(PapyrusColor.iconPrimary.color(in: colorScheme).opacity(0.5))
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: PapyrusColor.accent.color(in: colorScheme)))
                .scaleEffect(1.2)

            Text("Loading subscription details...")
                .font(.custom(fontName, size: 16))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
        }
        .frame(maxWidth: .infinity, minHeight: 200)
    }
}
