//
//  PrimaryButton.swift
//  Reader
//
//  Created by Isaac Akalanne on 28/09/2025.
//

import PapyrusStyleKit
import SwiftUI

enum PrimaryButtonSize {
    case large
    case medium

    var fontSize: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 18
        }
    }

    var iconSize: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 18
        }
    }

    var horizontalPadding: CGFloat {
        switch self {
        case .large: return 40
        case .medium: return 36
        }
    }

    var verticalPadding: CGFloat {
        switch self {
        case .large: return 20
        case .medium: return 18
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .large: return 14
        case .medium: return 12
        }
    }

    var shadowRadius: CGFloat {
        switch self {
        case .large: return 6
        case .medium: return 4
        }
    }

    var shadowOffset: (x: CGFloat, y: CGFloat) {
        switch self {
        case .large: return (0, 3)
        case .medium: return (0, 2)
        }
    }
}

struct PrimaryButton: View {
    let type: PrimaryButtonType
    let size: PrimaryButtonSize
    let isLoading: Bool
    let fontName: String
    let action: () -> Void

    @Environment(\.papyrusColorScheme) private var colorScheme

    init(
        type: PrimaryButtonType = .newStory,
        size: PrimaryButtonSize = .large,
        isLoading: Bool = false,
        fontName: String = "Georgia",
        action: @escaping () -> Void
    ) {
        self.type = type
        self.size = size
        self.isLoading = isLoading
        self.fontName = fontName
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                HStack(spacing: 12) {
                    Image(systemName: type.icon)
                        .font(.system(size: size.iconSize))
                    Text(type.title)
                        .font(.custom(fontName, size: size.fontSize))
                        .fontWeight(.medium)
                }
                .opacity(isLoading ? 0 : 1)

                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: PapyrusColor.background.color(in: colorScheme)))
                        .scaleEffect(size == .large ? 1.0 : 0.9)
                }
            }
            .foregroundColor(PapyrusColor.background.color(in: colorScheme))
            .padding(.horizontal, size.horizontalPadding)
            .padding(.vertical, size.verticalPadding)
            .background(
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                PapyrusColor.buttonGradientTop.color(in: colorScheme),
                                PapyrusColor.buttonGradientBottom.color(in: colorScheme),
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(isLoading ? 0.6 : 1.0)
                    .shadow(
                        color: Color.black.opacity(0.2),
                        radius: size.shadowRadius,
                        x: size.shadowOffset.x,
                        y: size.shadowOffset.y
                    )
            )
        }
        .disabled(isLoading)
        .accessibilityIdentifier(type.accessibilityIdentifier)
        .scaleEffect(isLoading ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isLoading)
    }
}
