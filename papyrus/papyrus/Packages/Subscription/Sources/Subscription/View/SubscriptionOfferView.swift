//
//  SubscriptionOfferView.swift
//  Subscription
//

import PapyrusStyleKit
import SwiftUI

struct SubscriptionOfferView: View {
    let fontName: String
    @EnvironmentObject var store: SubscriptionStore
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 24) {
            headline
            features

            if let product = store.state.product {
                VStack(spacing: 16) {
                    price(of: product)
                    subscribeButton
                    RestorePurchasesButton(fontName: fontName)
                    legalLinks
                }
            }
        }
    }

    private var headline: some View {
        VStack(spacing: 16) {
            Text("Unlock Your\nCreative Potential")
                .font(.custom(fontName, size: 24))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Text("Create unlimited chapters and bring your stories to life")
                .font(.custom(fontName, size: 16))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
                .multilineTextAlignment(.center)
        }
    }

    private var features: some View {
        VStack(spacing: 20) {
            featureItem(icon: "book.fill", text: "Unlimited chapter creation")
            featureItem(icon: "sparkles", text: "AI-powered story generation")
            featureItem(icon: "arrow.clockwise", text: "Automatic story sequels")
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(PapyrusColor.backgroundSecondary.color(in: colorScheme).opacity(0.4))
        )
    }

    private func featureItem(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(PapyrusColor.accent.color(in: colorScheme))
                .frame(width: 28)

            Text(text)
                .font(.custom(fontName, size: 16))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))

            Spacer()
        }
    }

    private func price(of product: SubscriptionProduct) -> some View {
        VStack(spacing: 4) {
            Text(product.displayPrice)
                .font(.custom(fontName, size: 28))
                .foregroundColor(PapyrusColor.accent.color(in: colorScheme))

            Text("per month")
                .font(.custom(fontName, size: 14))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
        }
    }

    private var subscribeButton: some View {
        Button {
            store.dispatch(.purchaseSubscription)
        } label: {
            ZStack {
                if store.state.isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Subscribe Now")
                        .font(.custom(fontName, size: 18))
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(PapyrusColor.accent.color(in: colorScheme))
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(store.state.isPurchasing)
        .accessibilityIdentifier("subscription.subscribe")
    }

    private var legalLinks: some View {
        HStack(spacing: 16) {
            link("Privacy Policy", to: "https://www.smileydude.co.uk/post/papyrus-privacy-policy")
            link("Terms of Use (EULA)", to: "https://www.smileydude.co.uk/post/papyrus-terms-of-use-eula")
        }
    }

    private func link(_ title: String, to address: String) -> some View {
        Link(destination: URL(string: address)!) {
            Text(title)
                .font(.custom(fontName, size: 12))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
                .underline()
        }
    }
}
