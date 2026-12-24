//
//  AnimatedEllipsis.swift
//  Reader
//

import SwiftUI

struct AnimatedEllipsis: View {
    @State private var visibleDots = 0

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0 ..< 3, id: \.self) { index in
                Text(".")
                    .opacity(index < visibleDots ? 1 : 0)
            }
        }
        .task {
            while (try? await Task.sleep(for: .seconds(0.6))) != nil {
                withAnimation { visibleDots = (visibleDots + 1) % 4 }
            }
        }
    }
}
