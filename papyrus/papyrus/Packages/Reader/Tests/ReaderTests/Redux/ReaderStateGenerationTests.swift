//
//  ReaderStateGenerationTests.swift
//  ReaderTests
//

@testable import Reader
import ReaderMocks
import Testing
import TextGeneration

struct ReaderStateGenerationTests {
    @Test
    func startLoading_thenStopLoading() {
        var state = ReaderState.arrange

        state.startLoading(.writingChapter)
        #expect(state == .arrange(isLoading: true, loadingStep: .writingChapter))

        state.stopLoading()
        #expect(state == ReaderState())
    }

    @Test
    func startSequel_withoutStory_createsNoSequel() {
        var state = ReaderState.arrange(showStoryForm: true)

        state.startSequel()

        #expect(state == .arrange(isLoading: true, loadingStep: .creatingPlotOutline, isSequelMode: true))
    }

    @Test
    func finish_withNextStep_keepsEarlierFailure() {
        let story = Story()
        var state = ReaderState.arrange(failedGenerationAction: .createSequel)

        state.finish(.plotOutline, with: story)

        #expect(state == .arrange(loadedStories: [story], isLoading: true, failedGenerationAction: .createSequel))
    }

    @Test
    func finish_storyDeletedMeanwhile_stopsLoadingWithoutBringingItBack() {
        let story = Story()
        var state = ReaderState.arrange(isLoading: true, loadingStep: .creatingPlotOutline)
        state.deletedStoryIds = [story.id]
        var expectedState = state
        expectedState.isLoading = false
        expectedState.loadingStep = .idle

        state.finish(.plotOutline, with: story)

        #expect(state == expectedState)
    }

    @Test
    func finish_stepBeforeChapter_replacesWholeLoadedStory() {
        let loadedStory = Story(title: "Old", chapters: [Chapter(content: "One")])
        let generatedStory = Story(id: loadedStory.id, title: "New")
        var state = ReaderState.arrange(loadedStories: [loadedStory])

        state.finish(.storyDetails, with: generatedStory)

        #expect(state.loadedStories == [generatedStory])
    }
}
