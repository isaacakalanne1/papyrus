//
//  SegmentedOptionRow.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI
import UIKit

struct SegmentedOptionRow<Value: Hashable, Options: View>: View {
    let title: String
    @Binding var selection: Value
    let fontName: String
    @ViewBuilder let options: Options
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        HStack {
            Text(title)
                .font(.custom(fontName, size: 14))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
            Spacer()
            Picker(title, selection: $selection) {
                options
            }
            .pickerStyle(.segmented)
            .frame(width: 180)
            .onAppear(perform: styleSegmentedControls)
        }
    }

    private func styleSegmentedControls() {
        let appearance = UISegmentedControl.appearance()
        appearance.selectedSegmentTintColor = UIColor(PapyrusColor.buttonGradientTop.color(in: colorScheme))
        appearance.backgroundColor = UIColor(PapyrusColor.backgroundSecondary.color(in: colorScheme))
        appearance.setTitleTextAttributes(
            [.foregroundColor: UIColor(PapyrusColor.background.color(in: colorScheme))],
            for: .selected
        )
        appearance.setTitleTextAttributes(
            [.foregroundColor: UIColor(PapyrusColor.textSecondary.color(in: colorScheme))],
            for: .normal
        )
    }
}
