//
//  PopupCardBackground.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI

struct PopupCardBackground: View {
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        PapyrusColor.background.color(in: colorScheme),
                        PapyrusColor.backgroundSecondary.color(in: colorScheme),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}
