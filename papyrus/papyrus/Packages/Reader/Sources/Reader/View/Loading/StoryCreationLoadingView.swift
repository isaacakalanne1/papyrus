//
//  StoryCreationLoadingView.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI

struct StoryCreationLoadingView: View {
    let stage: StoryCreationStage
    let fontName: String
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                PulsingBadge(
                    icon: "book.pages",
                    iconSize: 14,
                    iconColor: PapyrusColor.borderPrimary.color(in: colorScheme),
                    gradient: [
                        Color(red: 0.94, green: 0.90, blue: 0.82),
                        Color(red: 0.92, green: 0.88, blue: 0.79),
                    ],
                    diameter: 32,
                    pulseScale: 1.1,
                    pulseDuration: 1.8
                )

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(stage.title)
                            .font(.custom(fontName, size: 15))
                            .fontWeight(.semibold)
                            .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))

                        Spacer()

                        Text(stage.stepLabel)
                            .font(.custom(fontName, size: 12))
                            .fontWeight(.medium)
                            .foregroundColor(PapyrusColor.iconSecondary.color(in: colorScheme))
                    }

                    LoadingProgressBar(progress: stage.progress)
                }
            }

            Text("Crafting your unique story foundation")
                .font(.custom(fontName, size: 13))
                .italic()
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .loadingBanner()
    }
}
