//
//  ReadingBackground.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI
import UIKit

/// The user's background image, dimmed so text stays readable, or the theme's gradient without one.
struct ReadingBackground: View {
    let context: BackgroundImageContext
    var gradientSafeAreaEdges: Edge.Set = []

    @Environment(\.papyrusColorScheme) private var colorScheme
    @Environment(\.papyrusBackgroundImage) private var backgroundImage

    var body: some View {
        if backgroundImage.usage.contains(context), let image = backgroundImage.image {
            ZStack {
                image
                    .resizable()
                    .scaledToFill()
                    .clipped()
                colorScheme.dimmingColor.opacity(0.55)
            }
        } else {
            LinearGradient(
                gradient: Gradient(colors: [
                    PapyrusColor.background.color(in: colorScheme),
                    PapyrusColor.backgroundSecondary.color(in: colorScheme),
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea(edges: gradientSafeAreaEdges)
        }
    }
}

extension PapyrusColorScheme {
    /// Black for dark themes (light text), white for light themes (dark text).
    var dimmingColor: Color {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        UIColor(background).getRed(&red, green: &green, blue: &blue, alpha: nil)
        let luminance = 0.299 * red + 0.587 * green + 0.114 * blue
        return luminance < 0.5 ? .black : .white
    }
}
