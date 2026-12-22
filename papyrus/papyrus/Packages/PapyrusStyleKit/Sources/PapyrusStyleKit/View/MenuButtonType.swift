//
//  MenuButtonType.swift
//  PapyrusStyleKit
//

import SwiftUI

public enum MenuButtonType: Sendable {
    case menu
    case settings
    case previous
    case next
    case close
    case largeClose

    public var icon: String {
        switch self {
        case .menu: return "text.alignleft"
        case .settings: return "gearshape"
        case .previous: return "chevron.left"
        case .next: return "chevron.right"
        case .close, .largeClose: return "xmark.circle.fill"
        }
    }

    public var accessibilityIdentifier: String {
        switch self {
        case .menu: return "menuButton.menu"
        case .settings: return "menuButton.settings"
        case .previous: return "menuButton.previous"
        case .next: return "menuButton.next"
        case .close: return "menuButton.close"
        case .largeClose: return "menuButton.largeClose"
        }
    }

    public var size: CGFloat {
        switch self {
        case .menu, .settings: return 20
        case .previous, .next: return 16
        case .close: return 24
        case .largeClose: return 40
        }
    }

    public var frameSize: CGFloat {
        switch self {
        case .menu, .settings: return 44
        case .previous, .next: return 32
        case .close: return 24
        case .largeClose: return 40
        }
    }

    public var weight: Font.Weight {
        switch self {
        case .menu, .settings: return .regular
        case .previous, .next: return .medium
        case .close, .largeClose: return .regular
        }
    }

    public func color(in scheme: PapyrusColorScheme) -> Color {
        switch self {
        case .close, .largeClose: return PapyrusColor.iconPrimary.color(in: scheme)
        default: return PapyrusColor.iconSecondary.color(in: scheme)
        }
    }
}
