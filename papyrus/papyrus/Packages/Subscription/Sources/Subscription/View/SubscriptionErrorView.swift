//
//  SubscriptionErrorView.swift
//  Subscription
//

import PapyrusStyleKit
import SwiftUI

struct SubscriptionErrorView: View {
    let message: String
    let fontName: String
    @EnvironmentObject var store: SubscriptionStore
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundColor(Color(red: 0.8, green: 0.4, blue: 0.3))

            Text(message)
                .font(.custom(fontName, size: 14))
                .foregroundColor(PapyrusColor.error.color(in: colorScheme))

            Spacer()

            Button(action: {
                store.dispatch(.clearError)
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(PapyrusColor.error.color(in: colorScheme))
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(red: 1, green: 0.9, blue: 0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(red: 0.8, green: 0.4, blue: 0.3).opacity(0.3), lineWidth: 1)
                )
        )
    }
}
