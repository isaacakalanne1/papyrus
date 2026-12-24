//
//  ReaderMiddlewareTests.swift
//  Reader
//
//  Created by Isaac Akalanne on 03/10/2025.
//

import Foundation
@testable import Reader
@testable import ReaderMocks
import Settings
import SettingsMocks
import SubscriptionMocks
import Testing
import TextGeneration

@MainActor
class ReaderMiddlewareTests {
    // MARK: - Story Creation Tests

    @Test(arguments: [
        (StoryMode.story, StoryCreationStep.plotOutline),
        (.interactive, .openingParagraph),
    ])
    func createStory_generatesFirstStep(mode: StoryMode, step: StoryCreationStep) async {
        let story = Story(title: "Test Story", mode: mode)
        let state = ReaderState(story: story)

        let result = await readerMiddleware(state, .createStory(mode), MockReaderEnvironment())

        #expect(result == .generate(step, story))
    }

    @Test
    func createSequel_canCreate_returnsBeginCreateSequel() async {
        let state = ReaderState(
            story: Story(title: "Test Story"),
            settingsState: SettingsState(isSubscribed: true)
        )
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .createSequel, environment)

        #expect(result == .beginCreateSequel)
    }

    @Test
    func createSequel_cannotCreate_returnsSetShowSubscriptionSheet() async {
        let state = ReaderState(
            story: Story(chapters: [
                Chapter(content: ""),
                Chapter(content: ""),
            ]),
            settingsState: SettingsState(isSubscribed: false)
        )
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .createSequel, environment)

        #expect(result == .setShowSubscriptionSheet(true))
    }

    // MARK: - Pipeline Tests

    @Test
    func generate_success_returnsOnGenerated() async {
        let environment = MockReaderEnvironment()
        let inputStory = Story(title: "Input Story")
        let outputStory = Story(title: "Output Story")
        environment.createPlotOutlineReturnValue = outputStory

        let result = await readerMiddleware(ReaderState(), .generate(.plotOutline, inputStory), environment)

        #expect(environment.createPlotOutlineCalledWith == inputStory)
        #expect(result == .onGenerated(.plotOutline, outputStory))
    }

    @Test
    func generate_failure_returnsFailedToCreateChapterWithSameAction() async {
        let environment = MockReaderEnvironment()
        environment.createPlotOutlineError = ReaderTestError("Plot outline failed")
        let action = ReaderAction.generate(.plotOutline, Story())

        let result = await readerMiddleware(ReaderState(), action, environment)

        #expect(result == .failedToCreateChapter(action))
    }

    @Test(arguments: [StoryCreationStep.openingParagraph, .nextParagraph])
    func generate_paragraph_usesSentenceCountFromSettings(step: StoryCreationStep) async {
        let environment = MockReaderEnvironment()
        let state = ReaderState(settingsState: SettingsState(sentenceCount: 7))

        _ = await readerMiddleware(state, .generate(step, Story()), environment)

        #expect(environment.generateParagraphCalledWithSentenceCount == 7)
    }

    @Test
    func generate_chapterWithoutSummaries_generatesStoryDetailsInstead() async {
        let environment = MockReaderEnvironment()
        let story = Story(chapterSummaries: [], title: "Legacy Story")

        let result = await readerMiddleware(ReaderState(), .generate(.chapter, story), environment)

        #expect(!environment.createChapterCalled)
        #expect(result == .generate(.storyDetails, story))
    }

    @Test
    func onGenerated_withNextStep_generatesIt() async {
        let story = Story(title: "Test Story")

        let result = await readerMiddleware(ReaderState(), .onGenerated(.plotOutline, story), MockReaderEnvironment())

        #expect(result == .generate(.chapterBreakdown, story))
    }

    @Test
    func onGenerated_chapterForCurrentStory_savesIt() async {
        let story = Story(title: "Test Story", chapters: [Chapter(content: "")])

        let result = await readerMiddleware(ReaderState(story: story), .onGenerated(.chapter, story), MockReaderEnvironment())

        #expect(result == .saveStory(story))
    }

    @Test
    func onGenerated_chapterForDifferentStory_savesItsLatestState() async {
        let story = Story(title: "Other Story")
        var latestStory = story
        latestStory.scrollOffset = 120
        let state = ReaderState(loadedStories: [latestStory], story: Story(title: "Current Story"))

        let result = await readerMiddleware(state, .onGenerated(.chapter, story), MockReaderEnvironment())

        #expect(result == .saveStory(latestStory))
    }

    @Test
    func onGenerated_paragraphForDifferentStory_savesIt() async {
        let state = ReaderState(story: Story(title: "Current Story"))
        let story = Story(title: "Other Story", mode: .interactive)

        let result = await readerMiddleware(state, .onGenerated(.nextParagraph, story), MockReaderEnvironment())

        #expect(result == .saveStory(story))
    }

    @Test
    func retryGeneration_returnsFailedAction() async {
        let action = ReaderAction.generate(.title, Story())

        let result = await readerMiddleware(ReaderState(), .retryGeneration(action), MockReaderEnvironment())

        #expect(result == action)
    }

    // MARK: - Subscription Gate Tests

    @Test(arguments: [true, false])
    func freeLimitReached_checksSubscriptionBeforeGenerating(isSubscribed: Bool) async {
        let subscriptionEnvironment = MockSubscriptionEnvironment()
        subscriptionEnvironment.checkSubscriptionStatusReturnValue = isSubscribed
        let environment = MockReaderEnvironment(subscriptionEnvironment: subscriptionEnvironment)
        let story = Story(chapters: Array(repeating: Chapter(), count: 20))
        let state = ReaderState(story: story, settingsState: SettingsState(isSubscribed: false))

        let sequel = await readerMiddleware(state, .createSequel, environment)
        let chapter = await readerMiddleware(state, .createChapter(story), environment)
        let paragraph = await readerMiddleware(state, .submitInteractiveAction(story, nil), environment)

        #expect(subscriptionEnvironment.checkSubscriptionStatusCallCount == 3)
        if isSubscribed {
            #expect(sequel == .beginCreateSequel)
            #expect(chapter == .generate(.chapter, story))
            guard case .generate(.nextParagraph, _) = paragraph else {
                Issue.record("Expected a paragraph to be generated")
                return
            }
        } else {
            #expect([sequel, chapter, paragraph].allSatisfy { $0 == .setShowSubscriptionSheet(true) })
        }
    }

    @Test
    func submitInteractiveAction_appendsPendingChapterWithAction() async {
        let story = Story(chapters: [Chapter(content: "One")], mode: .interactive)

        let result = await readerMiddleware(
            ReaderState(story: story),
            .submitInteractiveAction(story, .next("Run")),
            MockReaderEnvironment()
        )

        guard case let .generate(.nextParagraph, pendingStory) = result else {
            Issue.record("Expected a paragraph to be generated")
            return
        }
        #expect(pendingStory.chapters.count == 2)
        #expect(pendingStory.chapters.last?.content == "")
        #expect(pendingStory.chapters.last?.action == .next("Run"))
    }

    // MARK: - Create Chapter Tests

    @Test
    func createChapter_canCreate_generatesChapter() async {
        let state = ReaderState(
            story: Story(title: "Test Story"),
            settingsState: SettingsState(isSubscribed: true)
        )
        let environment = MockReaderEnvironment()
        let story = Story(title: "Chapter Story")

        let result = await readerMiddleware(state, .createChapter(story), environment)

        #expect(result == .generate(.chapter, story))
    }

    @Test
    func createChapter_cannotCreate_returnsSetShowSubscriptionSheet() async {
        let state = ReaderState(
            story: Story(chapters: [
                Chapter(content: ""),
                Chapter(content: ""),
            ]),
            settingsState: SettingsState(isSubscribed: false)
        )
        let environment = MockReaderEnvironment()
        let story = Story(title: "Chapter Story")

        let result = await readerMiddleware(state, .createChapter(story), environment)

        #expect(result == .setShowSubscriptionSheet(true))
    }

    // MARK: - Story Management Tests

    @Test
    func loadAllStories_success_returnsOnLoadedStories() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let stories = [
            Story(title: "Story 1"),
            Story(title: "Story 2"),
        ]
        environment.loadAllStoriesReturnValue = stories

        let result = await readerMiddleware(state, .loadAllStories, environment)

        #expect(environment.loadAllStoriesCalled)
        #expect(result == .onLoadedStories(stories))
    }

    @Test
    func loadAllStories_failure_returnsFailedToLoadStories() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        environment.loadAllStoriesError = ReaderTestError("Load failed")

        let result = await readerMiddleware(state, .loadAllStories, environment)

        #expect(environment.loadAllStoriesCalled)
        #expect(result == .failedToLoadStories)
    }

    @Test
    func deleteStory_success_returnsOnDeletedStory() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let storyId = UUID()

        let result = await readerMiddleware(state, .deleteStory(storyId), environment)

        #expect(environment.deleteStoryWithIdCalled)
        #expect(environment.deleteStoryWithIdCalledWith == storyId)
        #expect(result == .onDeletedStory(storyId))
    }

    @Test
    func deleteStory_failure_returnsFailedToLoadStories() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let storyId = UUID()
        environment.deleteStoryWithIdError = ReaderTestError("Delete failed")

        let result = await readerMiddleware(state, .deleteStory(storyId), environment)

        #expect(environment.deleteStoryWithIdCalled)
        #expect(result == .failedToLoadStories)
    }

    // MARK: - Chapter Navigation Tests

    @Test
    func updateChapterIndex_returnsSaveStory() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let story = Story(title: "Test Story")

        let result = await readerMiddleware(state, .updateChapterIndex(story, 1), environment)

        #expect(result == .saveStory(story))
    }

    // MARK: - Save Story Tests

    @Test
    func saveStory_success_returnsNil() async {
        let environment = MockReaderEnvironment()
        let story = Story(title: "Test Story")

        let result = await readerMiddleware(ReaderState(), .saveStory(story), environment)

        #expect(environment.saveStoryWithRelationshipsCalledWith == story)
        #expect(result == nil)
    }

    @Test
    func saveStory_failure_returnsNil() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let story = Story(title: "Test Story")
        environment.saveStoryError = ReaderTestError("Save failed")

        let result = await readerMiddleware(state, .saveStory(story), environment)

        #expect(environment.saveStoryCalled)
        #expect(result == nil)
    }

    // MARK: - Scroll Offset Tests

    @Test
    func updateScrollOffset_withStory_savesStoryWithNewOffset() async {
        var story = Story(scrollOffset: 100, title: "Test Story")
        let state = readerReducer(ReaderState(story: story), .updateScrollOffset(250))
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .updateScrollOffset(250), environment)

        story.scrollOffset = 250
        #expect(environment.saveStoryCallHistory == [story])
        #expect(result == nil)
    }

    @Test
    func updateScrollOffset_noStory_returnsNil() async {
        let state = ReaderState(story: nil)
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .updateScrollOffset(0), environment)

        #expect(!environment.saveStoryCalled)
        #expect(result == nil)
    }

    @Test
    func updateScrollOffset_saveFailure_returnsNil() async {
        let story = Story(title: "Test Story")
        let state = ReaderState(story: story)
        let environment = MockReaderEnvironment()
        environment.saveStoryError = ReaderTestError("Save failed")

        let result = await readerMiddleware(state, .updateScrollOffset(0), environment)

        #expect(environment.saveStoryCalled)
        #expect(result == nil)
    }

    // MARK: - Subscription Tests

    @Test
    func loadSubscriptions_callsEnvironment() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .loadSubscriptions, environment)

        #expect(environment.loadSubscriptionsCalled)
        #expect(result == nil)
    }

    // MARK: - Begin Create Sequel Tests

    @Test
    func beginCreateSequel_withStories_callsCreateSequelPlotOutline() async {
        let currentStory = Story(title: "Current Story")
        let sequelStory = Story(title: "Sequel Story")
        let state = ReaderState(
            story: currentStory,
            sequelStory: sequelStory
        )
        let environment = MockReaderEnvironment()
        let outputStory = Story(title: "Output Sequel")
        environment.createSequelPlotOutlineReturnValue = outputStory

        let result = await readerMiddleware(state, .beginCreateSequel, environment)

        #expect(environment.saveStoryCalled)
        #expect(environment.saveStoryCalledWith?.id == currentStory.id)
        #expect(environment.createSequelPlotOutlineCalled)
        #expect(environment.createSequelPlotOutlineCalledWith?.story.id == sequelStory.id)
        #expect(environment.createSequelPlotOutlineCalledWith?.previousStory.id == currentStory.id)
        #expect(result == .onGenerated(.plotOutline, outputStory))
    }

    @Test
    func beginCreateSequel_noCurrentStory_returnsFailedToCreateChapter() async {
        let state = ReaderState(
            story: nil,
            sequelStory: Story(title: "Sequel Story")
        )
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .beginCreateSequel, environment)

        #expect(result == .failedToCreateChapter(.beginCreateSequel))
    }

    @Test
    func beginCreateSequel_noSequelStory_returnsFailedToCreateChapter() async {
        let state = ReaderState(
            story: Story(title: "Current Story"),
            sequelStory: nil
        )
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .beginCreateSequel, environment)

        #expect(result == .failedToCreateChapter(.beginCreateSequel))
    }

    @Test
    func beginCreateSequel_saveFailure_returnsFailedToCreateChapter() async {
        let currentStory = Story(title: "Current Story")
        let sequelStory = Story(title: "Sequel Story")
        let state = ReaderState(
            story: currentStory,
            sequelStory: sequelStory
        )
        let environment = MockReaderEnvironment()
        environment.saveStoryError = ReaderTestError("Save failed")

        let result = await readerMiddleware(state, .beginCreateSequel, environment)

        #expect(environment.saveStoryCalled)
        #expect(result == .failedToCreateChapter(.beginCreateSequel))
    }

    @Test
    func beginCreateSequel_createSequelFailure_returnsFailedToCreateChapter() async {
        let currentStory = Story(title: "Current Story")
        let sequelStory = Story(title: "Sequel Story")
        let state = ReaderState(
            story: currentStory,
            sequelStory: sequelStory
        )
        let environment = MockReaderEnvironment()
        environment.createSequelPlotOutlineError = ReaderTestError("Create sequel failed")

        let result = await readerMiddleware(state, .beginCreateSequel, environment)

        #expect(environment.createSequelPlotOutlineCalled)
        #expect(result == .failedToCreateChapter(.beginCreateSequel))
    }

    // MARK: - Selected Story for Details Tests

    @Test
    func setSelectedStoryForDetails_withStory_returnsNil() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()
        let story = Story(title: "Test Story")

        let result = await readerMiddleware(state, .setSelectedStoryForDetails(story), environment)

        #expect(result == nil)
    }

    @Test
    func setSelectedStoryForDetails_withNil_returnsNil() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()

        let result = await readerMiddleware(state, .setSelectedStoryForDetails(nil), environment)

        #expect(result == nil)
    }

    // MARK: - Interactive Mode Tests

    @Test(arguments: [
        (ReaderAction.setInteractiveMode(.interactive), SettingsState(perspective: .thirdPerson, storyMode: .interactive, sentenceCount: 5)),
        (.setSentenceCount(8), SettingsState(perspective: .thirdPerson, storyMode: .story, sentenceCount: 8)),
        (.updatePerspective(.firstPerson), SettingsState(perspective: .firstPerson, storyMode: .story, sentenceCount: 5)),
    ])
    func settingsActions_saveReducedSettings(action: ReaderAction, expected: SettingsState) async {
        let settingsEnvironment = MockSettingsEnvironment()
        let environment = MockReaderEnvironment(settingsEnvironment: settingsEnvironment)
        let initialSettings = SettingsState(perspective: .thirdPerson, storyMode: .story, sentenceCount: 5)
        let state = readerReducer(ReaderState(settingsState: initialSettings), action)

        let result = await readerMiddleware(state, action, environment)

        #expect(settingsEnvironment.saveSettingsCallHistory == [expected])
        #expect(result == nil)
    }

    @Test
    func settingsActions_saveFailure_returnsNil() async {
        let settingsEnvironment = MockSettingsEnvironment()
        settingsEnvironment.saveSettingsError = ReaderTestError("Save failed")
        let environment = MockReaderEnvironment(settingsEnvironment: settingsEnvironment)

        let result = await readerMiddleware(ReaderState(), .setSentenceCount(8), environment)

        #expect(settingsEnvironment.saveSettingsCalled)
        #expect(result == nil)
    }

    // MARK: - No-op Actions Test

    @Test
    func noOpActions_returnNil() async {
        let state = ReaderState()
        let environment = MockReaderEnvironment()

        let noOpActions: [ReaderAction] = [
            .failedToCreateChapter(.beginCreateSequel),
            .dismissGenerationError,
            .confirmDeleteStory(Story()),
            .cancelDeleteStory,
            .updateSetting("Test Setting"),
            .updateMainCharacter("Test Character"),
            .onLoadedStories([]),
            .failedToLoadStories,
            .setStory(Story()),
            .onDeletedStory(UUID()),
            .refreshSettings(SettingsState()),
            .setShowStoryForm(true),
            .setShowSubscriptionSheet(true),
            .setSelectedStoryForDetails(Story()),
            .setMenuStatus(.storyOpen),
            .setDragOffset(100),
            .setIsSequelMode(true),
            .setCurrentScrollOffset(200),
        ]

        for action in noOpActions {
            let result = await readerMiddleware(state, action, environment)
            #expect(result == nil)
        }
    }
}
