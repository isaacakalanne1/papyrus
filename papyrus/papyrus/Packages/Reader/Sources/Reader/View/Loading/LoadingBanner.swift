//
//  LoadingBanner.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI

private struct LoadingBanner: ViewModifier {
    @Environment(\.papyrusColorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                PapyrusColor.background.color(in: colorScheme).opacity(0.95),
                                PapyrusColor.backgroundSecondary.color(in: colorScheme).opacity(0.95),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Rectangle()
                            .stroke(PapyrusColor.iconPrimary.color(in: colorScheme).opacity(0.1), lineWidth: 0.5)
                            .blur(radius: 0.5)
                    )
            )
    }
}

extension View {
    func loadingBanner() -> some View {
        modifier(LoadingBanner())
    }
}
