//
//  NewStoryFormHeader.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI

struct NewStoryFormHeader: View {
    let title: String
    let fontName: String
    let onClose: () -> Void
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        HStack {
            Text(title)
                .font(.custom(fontName, size: 20))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
                .accessibilityIdentifier("newStoryForm.title")

            Spacer()

            MenuButton(type: .close, action: onClose)
        }
    }
}
