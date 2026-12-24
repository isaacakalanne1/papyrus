//
//  StoryCreationStageTests.swift
//  ReaderTests
//

import CoreGraphics
@testable import Reader
import Testing

struct StoryCreationStageTests {
    @Test(arguments: [
        (.creatingPlotOutline, .plotOutline),
        (.creatingChapterBreakdown, .chapterBreakdown),
        (.preparingNarrative, .narrative),
        (.idle, nil),
        (.preparing, nil),
        (.writingChapter, nil),
    ] as [(LoadingStep, StoryCreationStage?)])
    func stageForLoadingStep(loadingStep: LoadingStep, expected: StoryCreationStage?) {
        #expect(StoryCreationStage(loadingStep) == expected)
    }

    @Test(arguments: [
        (.plotOutline, "Creating Plot Outline", "Step 1 of 4", 0.15),
        (.chapterBreakdown, "Planning Chapters", "Step 2 of 4", 0.5),
        (.narrative, "Preparing Narrative", "Step 3 of 4", 0.85),
    ] as [(StoryCreationStage, String, String, CGFloat)])
    func display(stage: StoryCreationStage, title: String, stepLabel: String, progress: CGFloat) {
        #expect(stage.title == title)
        #expect(stage.stepLabel == stepLabel)
        #expect(stage.progress == progress)
    }
}
