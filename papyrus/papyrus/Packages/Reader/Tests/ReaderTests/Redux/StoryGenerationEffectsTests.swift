//
//  StoryGenerationEffectsTests.swift
//  ReaderTests
//

import Foundation
@testable import Reader
@testable import ReaderMocks
import Settings
import Testing
import TextGeneration

struct StoryGenerationEffectsTests {
    private let environment = MockReaderEnvironment()

    private func makeEffects(_ state: ReaderState) -> StoryGenerationEffects {
        StoryGenerationEffects(state: state, environment: environment)
    }

    @Test(arguments: [(1, true), (2, false)])
    func requestSequelAndChapter_areFreeForFirstTwoChapters(chapterCount: Int, isFree: Bool) async {
        let story = Story(chapters: Array(repeating: Chapter(), count: chapterCount))
        let effects = makeEffects(ReaderState(story: story))

        let sequel = await effects.requestSequel()
        let chapter = await effects.requestChapter(of: story)

        let paywall = ReaderAction.setShowSubscriptionSheet(true)
        let expectedSequel = isFree ? ReaderAction.beginCreateSequel : paywall
        let expectedChapter = isFree ? ReaderAction.generate(.chapter, story) : paywall
        #expect(sequel == expectedSequel)
        #expect(chapter == expectedChapter)
    }

    @Test(arguments: [(19, true), (20, false)])
    func requestParagraph_isFreeForFirstTwentyChapters(chapterCount: Int, isFree: Bool) async {
        let story = Story(chapters: Array(repeating: Chapter(), count: chapterCount), mode: .interactive)

        let result = await makeEffects(ReaderState(story: story)).requestParagraph(of: story, after: .next("Run"))

        guard isFree else {
            #expect(result == .setShowSubscriptionSheet(true))
            return
        }
        guard case let .generate(.nextParagraph, pendingStory) = result else {
            Issue.record("Expected a paragraph to be generated")
            return
        }
        #expect(pendingStory.chapters.count == chapterCount + 1)
        #expect(pendingStory.chapters.last?.action == .next("Run"))
    }

    @Test
    func planSequel_saveFailure_doesNotRequestPlot() async {
        environment.saveStoryError = ReaderTestError("Save failed")
        let state = ReaderState(story: Story(title: "Current"), sequelStory: Story(title: "Sequel"))

        let result = await makeEffects(state).planSequel()

        #expect(result == .failedToCreateChapter(.beginCreateSequel))
        #expect(!environment.createSequelPlotOutlineCalled)
    }

    @Test
    func generate_chapterWithSummaries_writesChapter() async {
        let story = Story(chapterSummaries: [ChapterSummary(chapterNumber: 1, summary: "One")])

        let result = await makeEffects(ReaderState()).generate(.chapter, for: story)

        #expect(environment.createChapterCalledWith == story)
        #expect(result == .onGenerated(.chapter, story))
    }

    @Test(arguments: [StoryCreationStep.plotOutline, .chapter])
    func continuePipeline_deletedStory_stops(step: StoryCreationStep) {
        let story = Story(title: "Deleted")
        var state = ReaderState()
        state.deletedStoryIds = [story.id]

        #expect(makeEffects(state).continuePipeline(after: step, with: story) == nil)
    }
}
