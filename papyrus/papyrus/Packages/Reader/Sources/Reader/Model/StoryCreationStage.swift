//
//  StoryCreationStage.swift
//  Reader
//

import CoreGraphics

enum StoryCreationStage: Int, CaseIterable {
    case plotOutline
    case chapterBreakdown
    case narrative

    init?(_ loadingStep: LoadingStep) {
        switch loadingStep {
        case .creatingPlotOutline: self = .plotOutline
        case .creatingChapterBreakdown: self = .chapterBreakdown
        case .preparingNarrative: self = .narrative
        case .idle, .preparing, .writingChapter: return nil
        }
    }

    var title: String {
        switch self {
        case .plotOutline: "Creating Plot Outline"
        case .chapterBreakdown: "Planning Chapters"
        case .narrative: "Preparing Narrative"
        }
    }

    var stepLabel: String {
        "Step \(rawValue + 1) of \(Self.allCases.count + 1)"
    }

    var progress: CGFloat {
        switch self {
        case .plotOutline: 0.15
        case .chapterBreakdown: 0.5
        case .narrative: 0.85
        }
    }
}
