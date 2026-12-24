//
//  LoadingProgressBar.swift
//  Reader
//

import PapyrusStyleKit
import SwiftUI

struct LoadingProgressBar: View {
    let progress: CGFloat
    @State private var shownProgress: CGFloat = 0
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(PapyrusColor.iconPrimary.color(in: colorScheme).opacity(0.2))

                RoundedRectangle(cornerRadius: 3)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.5, green: 0.35, blue: 0.2),
                                Color(red: 0.6, green: 0.45, blue: 0.3),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * shownProgress)
                    .animation(.easeOut(duration: 0.8), value: shownProgress)
            }
        }
        .frame(height: 3)
        .onAppear { shownProgress = progress }
        .onChange(of: progress) { _, newProgress in shownProgress = newProgress }
    }
}
