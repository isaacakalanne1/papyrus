//
//  LoadingView.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import PapyrusStyleKit
import SwiftUI

struct LoadingView: View {
    let loadingStep: LoadingStep
    var fontName = "Georgia"

    var body: some View {
        Group {
            if loadingStep == .writingChapter {
                ChapterWritingLoadingView(fontName: fontName)
            } else if let stage = StoryCreationStage(loadingStep) {
                StoryCreationLoadingView(stage: stage, fontName: fontName)
            }
        }
        .animation(.easeInOut(duration: 0.5), value: loadingStep)
    }
}

#Preview("Story Creation") {
    VStack(spacing: 0) {
        LoadingView(loadingStep: .creatingPlotOutline)

        PapyrusColor.background.color(in: .parchment)
    }
}

#Preview("Chapter Writing") {
    VStack(spacing: 0) {
        LoadingView(loadingStep: .writingChapter)

        PapyrusColor.background.color(in: .parchment)
    }
}
