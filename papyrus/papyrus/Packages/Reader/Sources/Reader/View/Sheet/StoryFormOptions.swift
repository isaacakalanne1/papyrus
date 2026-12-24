//
//  StoryFormOptions.swift
//  Reader
//

import PapyrusStyleKit
import Settings
import SwiftUI

struct StoryFormOptions: View {
    @Binding var perspective: StoryPerspective
    @Binding var storyMode: StoryMode
    let fontName: String
    @Environment(\.papyrusColorScheme) private var colorScheme
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 12) {
            toggle

            if isExpanded {
                SegmentedOptionRow(title: "Perspective", selection: $perspective, fontName: fontName) {
                    Text("1st person").tag(StoryPerspective.firstPerson)
                    Text("3rd person").tag(StoryPerspective.thirdPerson)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))

                SegmentedOptionRow(title: "Story Mode", selection: $storyMode, fontName: fontName) {
                    Text("Story").tag(StoryMode.story)
                    Text("Interactive").tag(StoryMode.interactive)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var toggle: some View {
        HStack {
            Text("More options")
                .font(.custom(fontName, size: 14))
            Spacer()
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .font(.system(size: 12, weight: .medium))
        }
        .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                isExpanded.toggle()
            }
        }
    }
}
