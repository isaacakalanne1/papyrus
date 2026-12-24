//
//  ChapterWritingLoadingView.swift
//  Reader
//
//  Created by Isaac Akalanne on 03/10/2025.
//

import PapyrusStyleKit
import SwiftUI

struct ChapterWritingLoadingView: View {
    let fontName: String
    @State private var quote: String?
    @Environment(\.papyrusColorScheme) private var colorScheme

    private static let quotes = [
        "Every chapter is a new beginning",
        "The story unfolds, one word at a time",
        "Creating worlds with every sentence",
        "Your characters await their next adventure",
        "Weaving narrative threads together",
    ]

    var body: some View {
        HStack(spacing: 16) {
            PulsingBadge(
                icon: "pencil.and.outline",
                iconSize: 18,
                iconColor: .white,
                gradient: [
                    PapyrusColor.accent.color(in: colorScheme),
                    Color(red: 0.7, green: 0.55, blue: 0.3),
                ],
                diameter: 40,
                pulseScale: 1.15,
                pulseDuration: 1.5
            )

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 0) {
                    Text("Writing Chapter")
                    AnimatedEllipsis()
                }
                .font(.custom(fontName, size: 18))
                .fontWeight(.semibold)
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))

                if let quote {
                    Text(quote)
                        .font(.custom(fontName, size: 13))
                        .italic()
                        .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }

            Spacer()
        }
        .loadingBanner()
        .task {
            try? await Task.sleep(for: .seconds(0.8))
            withAnimation { quote = Self.quotes.randomElement() }
        }
    }
}

#Preview {
    VStack(spacing: 0) {
        ChapterWritingLoadingView(fontName: "Georgia")

        PapyrusColor.background.color(in: .parchment)
    }
}
