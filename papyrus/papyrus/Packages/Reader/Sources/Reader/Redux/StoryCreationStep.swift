//
//  StoryCreationStep.swift
//  Reader
//

import Settings
import TextGeneration

public enum StoryCreationStep: Equatable, Sendable, CaseIterable {
    case plotOutline
    case chapterBreakdown
    case storyDetails
    case chapter

    case openingParagraph
    case title
    case nextParagraph

    static func first(for mode: StoryMode) -> StoryCreationStep {
        switch mode {
        case .story: .plotOutline
        case .interactive: .openingParagraph
        }
    }

    var next: StoryCreationStep? {
        switch self {
        case .plotOutline: .chapterBreakdown
        case .chapterBreakdown: .storyDetails
        case .storyDetails: .chapter
        case .openingParagraph: .title
        case .chapter, .title, .nextParagraph: nil
        }
    }

    var loadingStep: LoadingStep {
        switch self {
        case .plotOutline: .creatingPlotOutline
        case .chapterBreakdown: .creatingChapterBreakdown
        case .storyDetails, .title: .preparingNarrative
        case .chapter, .openingParagraph, .nextParagraph: .writingChapter
        }
    }
}

extension ReaderEnvironmentProtocol {
    func generate(_ step: StoryCreationStep, for story: Story, sentenceCount: Int) async throws -> Story {
        switch step {
        case .plotOutline: try await createPlotOutline(story: story)
        case .chapterBreakdown: try await createChapterBreakdown(story: story)
        case .storyDetails: try await getStoryDetails(story: story)
        case .title: try await getChapterTitle(story: story)
        case .chapter: try await createChapter(story: story)
        case .openingParagraph, .nextParagraph:
            try await generateParagraph(story: story, sentenceCount: sentenceCount)
        }
    }
}
