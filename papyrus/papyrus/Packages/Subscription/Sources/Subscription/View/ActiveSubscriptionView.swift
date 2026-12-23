//
//  ActiveSubscriptionView.swift
//  Subscription
//

import PapyrusStyleKit
import SwiftUI

struct ActiveSubscriptionView: View {
    let fontName: String
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 48))
                    .foregroundColor(Color(red: 0.4, green: 0.6, blue: 0.4))

                Text("You're subscribed!")
                    .font(.custom(fontName, size: 20))
                    .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))

                Text("Enjoy unlimited chapter creation")
                    .font(.custom(fontName, size: 16))
                    .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(PapyrusColor.backgroundSecondary.color(in: colorScheme).opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(PapyrusColor.borderPrimary.color(in: colorScheme), lineWidth: 1)
                    )
            )

            VStack(spacing: 8) {
                Text("Subscription Status")
                    .font(.custom(fontName, size: 14))
                    .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))

                Text("Active")
                    .font(.custom(fontName, size: 16))
                    .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
            }

            RestorePurchasesButton(fontName: fontName)
        }
    }
}
