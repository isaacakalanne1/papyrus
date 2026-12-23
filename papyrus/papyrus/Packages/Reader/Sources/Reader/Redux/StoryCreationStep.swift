//
//  StoryCreationStep.swift
//  Reader
//

import Settings
import TextGeneration

public enum StoryCreationStep: Equatable, Sendable, CaseIterable {
    case theme
    case plotOutline
    case plotSummary
    case chapterBreakdown
    case chapterSummaries
    case storyDetails
    case title
    case chapter

    case openingParagraph
    case nextParagraph

    static func first(for mode: StoryMode) -> StoryCreationStep {
        switch mode {
        case .story: .theme
        case .interactive: .openingParagraph
        }
    }

    func next(for story: Story) -> StoryCreationStep? {
        switch self {
        case .theme: .plotOutline
        case .plotOutline: .plotSummary
        case .plotSummary: .chapterBreakdown
        case .chapterBreakdown: .chapterSummaries
        case .chapterSummaries: story.maxNumberOfChapters > 0 ? .chapter : .storyDetails
        case .storyDetails: .title
        case .title: story.mode == .interactive ? nil : .chapter
        case .openingParagraph: .title
        case .chapter, .nextParagraph: nil
        }
    }

    var loadingStep: LoadingStep {
        switch self {
        case .theme: .identifyingTheme
        case .plotOutline: .creatingPlotOutline
        case .plotSummary: .condensingPlotOutline
        case .chapterBreakdown: .creatingChapterBreakdown
        case .chapterSummaries: .parsingChapterSummaries
        case .storyDetails: .analyzingStructure
        case .title: .preparingNarrative
        case .chapter, .openingParagraph, .nextParagraph: .writingChapter
        }
    }
}

extension ReaderEnvironmentProtocol {
    func generate(_ step: StoryCreationStep, for story: Story, sentenceCount: Int) async throws -> Story {
        switch step {
        case .theme: try await createStoryTheme(story: story)
        case .plotOutline: try await createPlotOutline(story: story)
        case .plotSummary: try await condensePlotOutline(story: story)
        case .chapterBreakdown: try await createChapterBreakdown(story: story)
        case .chapterSummaries: try await parseChapterSummaries(story: story)
        case .storyDetails: try await getStoryDetails(story: story)
        case .title: try await getChapterTitle(story: story)
        case .chapter: try await createChapter(story: story)
        case .openingParagraph, .nextParagraph:
            try await generateParagraph(story: story, sentenceCount: sentenceCount)
        }
    }
}
