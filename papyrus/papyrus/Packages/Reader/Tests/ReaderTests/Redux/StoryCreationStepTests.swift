//
//  StoryCreationStepTests.swift
//  Reader
//

import Foundation
@testable import Reader
@testable import ReaderMocks
import Settings
import Testing
import TextGeneration

@MainActor
struct StoryCreationStepTests {
    // MARK: - Order

    @Test(arguments: [
        (StoryMode.story, StoryCreationStep.theme),
        (.interactive, .openingParagraph),
    ])
    func first(mode: StoryMode, expected: StoryCreationStep) {
        #expect(StoryCreationStep.first(for: mode) == expected)
    }

    @Test(arguments: [
        (StoryCreationStep.theme, StoryCreationStep.plotOutline),
        (.plotOutline, .plotSummary),
        (.plotSummary, .chapterBreakdown),
        (.chapterBreakdown, .chapterSummaries),
        (.chapterSummaries, .storyDetails),
        (.storyDetails, .title),
        (.title, .chapter),
        (.chapter, nil),
        (.openingParagraph, .title),
        (.nextParagraph, nil),
    ] as [(StoryCreationStep, StoryCreationStep?)])
    func next(step: StoryCreationStep, expected: StoryCreationStep?) {
        #expect(step.next(for: Story()) == expected)
    }

    @Test
    func next_chapterSummaries_knownChapterCount_skipsToChapter() {
        #expect(StoryCreationStep.chapterSummaries.next(for: Story(maxNumberOfChapters: 5)) == .chapter)
    }

    @Test
    func next_title_interactiveStory_isFinished() {
        #expect(StoryCreationStep.title.next(for: Story(mode: .interactive)) == nil)
    }

    // MARK: - Loading Step

    @Test(arguments: [
        (StoryCreationStep.theme, LoadingStep.identifyingTheme),
        (.plotOutline, .creatingPlotOutline),
        (.plotSummary, .condensingPlotOutline),
        (.chapterBreakdown, .creatingChapterBreakdown),
        (.chapterSummaries, .parsingChapterSummaries),
        (.storyDetails, .analyzingStructure),
        (.title, .preparingNarrative),
        (.chapter, .writingChapter),
        (.openingParagraph, .writingChapter),
        (.nextParagraph, .writingChapter),
    ])
    func loadingStep(step: StoryCreationStep, expected: LoadingStep) {
        #expect(step.loadingStep == expected)
    }

    // MARK: - Generate

    @Test(arguments: StoryCreationStep.allCases)
    func generate_callsOnlyItsOwnRequest(step: StoryCreationStep) async throws {
        let environment = MockReaderEnvironment()
        let story = Story(title: "Test Story")

        _ = try await environment.generate(step, for: story, sentenceCount: 4)

        let requests: [(steps: [StoryCreationStep], calledWith: Story?)] = [
            ([.theme], environment.createStoryThemeCalledWith),
            ([.plotOutline], environment.createPlotOutlineCalledWith),
            ([.plotSummary], environment.condensePlotOutlineCalledWith),
            ([.chapterBreakdown], environment.createChapterBreakdownCalledWith),
            ([.chapterSummaries], environment.parseChapterSummariesCalledWith),
            ([.storyDetails], environment.getStoryDetailsCalledWith),
            ([.title], environment.getChapterTitleCalledWith),
            ([.chapter], environment.createChapterCalledWith),
            ([.openingParagraph, .nextParagraph], environment.generateParagraphCalledWith),
        ]
        for request in requests {
            #expect(request.calledWith == (request.steps.contains(step) ? story : nil))
        }
    }

    // MARK: - Whole Pipeline

    @Test
    func createStory_runsEveryStepThenSaves() async {
        let environment = makeEnvironment()
        let run = await dispatch(.createStory(.story), to: ReaderState(mainCharacter: "Ada", setting: "London"), environment)

        #expect(run.steps == [
            .theme, .plotOutline, .plotSummary, .chapterBreakdown, .chapterSummaries, .storyDetails, .title, .chapter,
        ])
        expectFinished(run.state)
        #expect(run.state.story?.mainCharacter == "Ada")
        #expect(run.state.story?.chapters.count == 1)
        #expect(environment.saveStoryCallHistory == [run.state.story])
    }

    @Test
    func createInteractiveStory_writesOpeningParagraphAndTitleThenSaves() async {
        let environment = makeEnvironment()
        let run = await dispatch(.createStory(.interactive), to: ReaderState(), environment)

        #expect(run.steps == [.openingParagraph, .title])
        expectFinished(run.state)
        #expect(run.state.story?.mode == .interactive)
        #expect(environment.saveStoryCallHistory == [run.state.story])
    }

    @Test
    func createSequel_joinsPipelineAfterPlotOutline() async {
        let original = Story(maxNumberOfChapters: 5, title: "Original", chapters: [Chapter(content: "One")])
        let environment = makeEnvironment()
        let run = await dispatch(.createSequel, to: ReaderState(story: original), environment)

        #expect(run.steps == [.plotSummary, .chapterBreakdown, .chapterSummaries, .storyDetails, .title, .chapter])
        expectFinished(run.state)
        #expect(run.state.story == original)
        #expect(run.state.sequelStory?.prequelIds == [original.id])
        #expect(run.state.sequelStory?.chapters.count == 1)
    }

    @Test
    func createSequel_savesFinishedSequel() async throws {
        let original = Story(maxNumberOfChapters: 5, title: "Original", chapters: [Chapter(content: "One")])
        let environment = makeEnvironment()
        let run = await dispatch(.createSequel, to: ReaderState(story: original), environment)

        let sequel = try #require(run.state.sequelStory)
        #expect(environment.saveStoryCallHistory == [original, sequel])
        #expect(environment.saveStoryWithRelationshipsCalledWith == sequel)
    }

    @Test
    func createChapter_afterSwitchingStory_savesItWithoutOverwritingNewerState() async throws {
        let story = makeStoryWithOneChapter()
        let other = Story(title: "Other")
        let environment = makeEnvironment()
        environment.duringCreateChapter = [.updateScrollOffset(120), .updateStoryTitle(story, "Renamed"), .setStory(other)]
        let run = await dispatch(
            .createChapter(story),
            to: ReaderState(loadedStories: [story, other], story: story),
            environment
        )

        var expected = story
        expected.scrollOffset = 120
        expected.title = "Renamed"
        expected.chapters.append(PipelineEnvironment.newChapter)
        #expect(run.state.story == other)
        #expect(run.state.loadedStories == [expected, other])
        #expect(environment.saveStoryWithRelationshipsCalledWith == expected)
    }

    @Test
    func createChapter_whileReading_keepsNewerState() async {
        let story = makeStoryWithOneChapter()
        let environment = makeEnvironment()
        environment.duringCreateChapter = [.updateScrollOffset(120)]
        let run = await dispatch(
            .createChapter(story),
            to: ReaderState(loadedStories: [story], story: story),
            environment
        )

        #expect(run.state.story?.scrollOffset == 120)
        #expect(run.state.story?.chapters.count == 2)
        #expect(environment.saveStoryWithRelationshipsCalledWith == run.state.story)
    }

    @Test
    func createChapter_storyDeletedMeanwhile_doesNotBringItBack() async {
        let story = makeStoryWithOneChapter()
        let environment = makeEnvironment()
        environment.duringCreateChapter = [.onDeletedStory(story.id)]
        let run = await dispatch(
            .createChapter(story),
            to: ReaderState(loadedStories: [story], story: story),
            environment
        )

        expectFinished(run.state)
        #expect(run.state.loadedStories.isEmpty)
        #expect(!environment.saveStoryCalled)
    }

    @Test
    func createStory_deletedMidPipeline_stopsWithoutSaving() async throws {
        let environment = makeEnvironment()
        let state = readerReducer(ReaderState(), .createStory(.story))
        let story = try #require(state.story)
        let run = await dispatch(
            .onGenerated(.theme, story),
            to: readerReducer(state, .onDeletedStory(story.id)),
            environment
        )

        #expect(run.steps.isEmpty)
        expectFinished(run.state)
        #expect(run.state.loadedStories.isEmpty)
        #expect(!environment.saveStoryCalled)
    }

    @Test
    func createChapter_storyWithoutSummaries_createsThemFirst() async {
        let story = Story(maxNumberOfChapters: 5, chapters: [Chapter(content: "One")])
        let run = await dispatch(.createChapter(story), to: ReaderState(story: story), makeEnvironment())

        #expect(run.steps == [.chapter, .chapterSummaries, .chapter])
        #expect(run.state.story?.chapters.count == 2)
    }

    @Test
    func submitInteractiveAction_writesNextParagraphThenSaves() async {
        let story = Story(chapters: [Chapter(content: "One")], mode: .interactive)
        let environment = makeEnvironment()
        let run = await dispatch(
            .submitInteractiveAction(story, .next("Run")),
            to: ReaderState(story: story, interactiveInputText: "Run"),
            environment
        )

        #expect(run.steps == [.nextParagraph])
        expectFinished(run.state)
        #expect(run.state.interactiveInputText.isEmpty)
        #expect(run.state.story?.chapters.last?.action == .next("Run"))
        #expect(environment.saveStoryCallHistory == [run.state.story])
    }

    @Test
    func failedStep_stopsPipeline_andRetryResumesFromThatStep() async throws {
        let environment = makeEnvironment()
        environment.createChapterBreakdownError = ReaderTestError()
        let failed = await dispatch(.createStory(.story), to: ReaderState(), environment)

        #expect(failed.steps == [.theme, .plotOutline, .plotSummary, .chapterBreakdown])
        #expect(!failed.state.isLoading)
        #expect(!environment.saveStoryCalled)
        let retryAction = try #require(failed.state.failedGenerationAction)

        environment.createChapterBreakdownError = nil
        let retried = await dispatch(.retryGeneration(retryAction), to: failed.state, environment)

        #expect(retried.steps == [.chapterBreakdown, .chapterSummaries, .storyDetails, .title, .chapter])
        expectFinished(retried.state)
        #expect(environment.saveStoryCalled)
    }

    // MARK: - Helpers

    /// Runs an action through the reducer and middleware, as the store does, until nothing more is dispatched.
    private func dispatch(
        _ action: ReaderAction,
        to initialState: ReaderState,
        _ environment: PipelineEnvironment
    ) async -> (state: ReaderState, steps: [StoryCreationStep]) {
        var state = initialState
        var steps: [StoryCreationStep] = []
        var nextAction: ReaderAction? = action
        while let action = nextAction {
            if case let .generate(step, _) = action { steps.append(step) }
            state = readerReducer(state, action)
            nextAction = await readerMiddleware(state, action, environment)
            if case .generate(.chapter, _) = action, case .onGenerated = nextAction {
                for userAction in environment.duringCreateChapter {
                    state = readerReducer(state, userAction)
                }
            }
        }
        return (state, steps)
    }

    private func makeEnvironment() -> PipelineEnvironment {
        PipelineEnvironment()
    }

    private func makeStoryWithOneChapter() -> Story {
        Story(
            chapterSummaries: [ChapterSummary(chapterNumber: 1, summary: "Summary")],
            maxNumberOfChapters: 5,
            title: "Story",
            chapters: [Chapter(content: "One")]
        )
    }

    private func expectFinished(_ state: ReaderState) {
        #expect(!state.isLoading)
        #expect(state.loadingStep == .idle)
        #expect(state.failedGenerationAction == nil)
    }
}

/// Adds the content later steps depend on; every other step returns the story unchanged.
private final class PipelineEnvironment: MockReaderEnvironment, @unchecked Sendable {
    static let newChapter = Chapter(content: "Chapter")

    /// What the user does while a chapter is being written.
    var duringCreateChapter: [ReaderAction] = []

    override func parseChapterSummaries(story: Story) async throws -> Story {
        var story = try await super.parseChapterSummaries(story: story)
        story.chapterSummaries = [ChapterSummary(chapterNumber: 1, summary: "Summary")]
        return story
    }

    override func createChapter(story: Story) async throws -> Story {
        var story = try await super.createChapter(story: story)
        story.chapters.append(Self.newChapter)
        return story
    }
}
