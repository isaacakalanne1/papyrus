//
//  RestorePurchasesButton.swift
//  Subscription
//

import PapyrusStyleKit
import SwiftUI

struct RestorePurchasesButton: View {
    let fontName: String
    @EnvironmentObject var store: SubscriptionStore
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        Button {
            store.dispatch(.checkSubscriptionStatus)
        } label: {
            Text("Restore Purchases")
                .font(.custom(fontName, size: 14))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
                .underline()
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(store.state.isPurchasing)
    }
}
