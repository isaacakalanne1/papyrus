//
//  ReaderReducerTests.swift
//  Reader
//
//  Created by Isaac Akalanne on 03/10/2025.
//

import Foundation
@testable import Reader
import Settings
import Testing
import TextGeneration

@MainActor
class ReaderReducerTests {
    // MARK: - Story Creation Tests

    @Test(arguments: [
        (StoryMode.story, LoadingStep.creatingPlotOutline),
        (.interactive, .writingChapter),
    ])
    func createStory(mode: StoryMode, loadingStep: LoadingStep) throws {
        let initialState = ReaderState.arrange(
            mainCharacter: "John Doe",
            setting: "Modern City",
            settingsState: SettingsState(perspective: .firstPerson),
            showStoryForm: true,
            isSequelMode: true
        )

        let newState = readerReducer(initialState, .createStory(mode))

        let story = try #require(newState.story)
        #expect(story.mainCharacter == "John Doe")
        #expect(story.setting == "Modern City")
        #expect(story.perspective == .firstPerson)
        #expect(story.mode == mode)

        var expectedState = initialState
        expectedState.isLoading = true
        expectedState.showStoryForm = false
        expectedState.loadingStep = loadingStep
        expectedState.isSequelMode = false
        expectedState.story = story

        #expect(newState == expectedState)
    }

    @Test
    func createSequel_noStateChange() {
        let originalStoryId = UUID()
        let originalStory = Story(
            id: originalStoryId,
            mainCharacter: "Original Character",
            setting: "Original Setting",
            title: "Original Story"
        )

        let initialState = ReaderState.arrange(
            mainCharacter: "Sequel Character",
            setting: "Sequel Setting",
            story: originalStory
        )

        let newState = readerReducer(initialState, .createSequel)

        var expectedState = initialState

        #expect(newState == expectedState)
    }

    @Test
    func beginCreateSequel() throws {
        let originalStory = Story(
            mainCharacter: "Original Character",
            setting: "Original Setting",
            chapterIndex: 1,
            maxNumberOfChapters: 2,
            scrollOffset: 50,
            sequelIds: [UUID()],
            title: "Original Story",
            chapters: [Chapter(content: "One"), Chapter(content: "Two")]
        )
        let initialState = ReaderState.arrange(
            mainCharacter: "Sequel Character",
            setting: "Sequel Setting",
            story: originalStory,
            settingsState: SettingsState(perspective: .firstPerson),
            showStoryForm: true
        )

        let newState = readerReducer(initialState, .beginCreateSequel)

        let sequelId = try #require(newState.sequelStory?.id)
        #expect(sequelId != originalStory.id)

        var expectedSequel = originalStory
        expectedSequel.id = sequelId
        expectedSequel.mainCharacter = "Sequel Character"
        expectedSequel.setting = "Sequel Setting"
        expectedSequel.perspective = .firstPerson
        expectedSequel.chapters = []
        expectedSequel.chapterIndex = 0
        expectedSequel.maxNumberOfChapters = 0
        expectedSequel.scrollOffset = 0
        expectedSequel.prequelIds = [originalStory.id]
        expectedSequel.sequelIds = []
        expectedSequel.title = ""

        var expectedState = initialState
        expectedState.isLoading = true
        expectedState.showStoryForm = false
        expectedState.loadingStep = .creatingPlotOutline
        expectedState.isSequelMode = true
        expectedState.sequelStory = expectedSequel

        #expect(newState == expectedState)
    }

    @Test
    func createChapter_startsLoadingSoItIsNotRequestedTwice() {
        let story = Story(maxNumberOfChapters: 5, chapters: [Chapter(content: "One")])
        let initialState = ReaderState.arrange(story: story, settingsState: SettingsState(isSubscribed: true))

        let newState = readerReducer(initialState, .createChapter(story))

        #expect(initialState.shouldWriteNextChapter(of: story))
        #expect(!newState.shouldWriteNextChapter(of: story))
    }

    // MARK: - Pipeline Tests

    @Test(arguments: StoryCreationStep.allCases)
    func generate(step: StoryCreationStep) {
        let story = Story()
        let initialState = ReaderState.arrange

        var expectedState = initialState
        expectedState.isLoading = true
        expectedState.loadingStep = step.loadingStep
        expectedState.loadedStories = [story]

        #expect(readerReducer(initialState, .generate(step, story)) == expectedState)
    }

    @Test
    func onGenerated_withNextStep_keepsLoading() {
        let story = Story()
        let initialState = ReaderState.arrange(isLoading: true, loadingStep: .creatingPlotOutline)

        var expectedState = initialState
        expectedState.loadedStories = [story]

        #expect(readerReducer(initialState, .onGenerated(.plotOutline, story)) == expectedState)
    }

    @Test(arguments: [
        (StoryCreationStep.chapter, StoryMode.story),
        (.title, .interactive),
        (.nextParagraph, .interactive),
    ])
    func onGenerated_lastStep_finishesLoading(step: StoryCreationStep, mode: StoryMode) {
        let story = Story(mode: mode)
        let initialState = ReaderState.arrange(
            isLoading: true,
            loadingStep: .writingChapter,
            failedGenerationAction: .generate(step, story)
        )

        var expectedState = initialState
        expectedState.isLoading = false
        expectedState.loadingStep = .idle
        expectedState.failedGenerationAction = nil
        expectedState.loadedStories = [story]

        #expect(readerReducer(initialState, .onGenerated(step, story)) == expectedState)
    }

    @Test
    func onGenerated_onlyNextParagraphClearsInput() {
        let initialState = ReaderState(interactiveInputText: "Run")

        #expect(readerReducer(initialState, .onGenerated(.nextParagraph, Story())).interactiveInputText.isEmpty)
        #expect(readerReducer(initialState, .onGenerated(.chapter, Story())).interactiveInputText == "Run")
    }

    @Test
    func onGenerated_updatesSequelStory() {
        let sequel = Story(title: "Initial")
        var updatedSequel = sequel
        updatedSequel.title = "Updated"

        let newState = readerReducer(.arrange(sequelStory: sequel), .onGenerated(.plotOutline, updatedSequel))

        #expect(newState.sequelStory == updatedSequel)
        #expect(newState.story == nil)
        #expect(newState.loadedStories == [updatedSequel])
    }

    @Test
    func submitInteractiveAction_startsLoadingAndForgetsUndoneChapters() {
        let initialState = ReaderState(undoneChapters: [Chapter(content: "Undone")])

        var expectedState = initialState
        expectedState.isLoading = true
        expectedState.undoneChapters = []

        #expect(readerReducer(initialState, .submitInteractiveAction(Story(), nil)) == expectedState)
    }

    @Test
    func retryGeneration_clearsErrorAndStartsLoading() {
        let action = ReaderAction.generate(.title, Story())
        let initialState = ReaderState.arrange(failedGenerationAction: action)

        var expectedState = initialState
        expectedState.isLoading = true
        expectedState.loadingStep = .preparing
        expectedState.failedGenerationAction = nil

        #expect(readerReducer(initialState, .retryGeneration(action)) == expectedState)
    }

    @Test
    func createChapter_noStateChange() {
        let initialState = ReaderState.arrange

        var expectedState = initialState

        let newState = readerReducer(initialState, .createChapter(Story()))

        #expect(newState == expectedState)
    }

    @Test
    func onGenerated_chapter_withMatchingStoryId() {
        let storyId = UUID()
        let existingStory = Story(id: storyId, title: "Existing Story")
        let updatedStory = Story(id: storyId, title: "Updated Story")

        let initialState = ReaderState.arrange(
            story: existingStory,
            isLoading: true,
            loadingStep: .writingChapter
        )

        var expectedState = initialState
        expectedState.story = updatedStory
        expectedState.isLoading = false
        expectedState.loadingStep = .idle
        expectedState.loadedStories = [updatedStory]

        let newState = readerReducer(initialState, .onGenerated(.chapter, updatedStory))

        #expect(newState == expectedState)
    }

    @Test
    func onGenerated_chapter_withDifferentStoryId() {
        let currentStoryId = UUID()
        let differentStoryId = UUID()
        let currentStory = Story(id: currentStoryId, title: "Current Story")
        let updatedStory = Story(id: differentStoryId, title: "Different Story")

        let initialState = ReaderState.arrange(
            story: currentStory,
            isLoading: true,
            loadingStep: .writingChapter
        )

        var expectedState = initialState
        expectedState.story = currentStory
        expectedState.isLoading = false
        expectedState.loadingStep = .idle
        expectedState.loadedStories = [updatedStory]

        let newState = readerReducer(initialState, .onGenerated(.chapter, updatedStory))

        #expect(newState == expectedState)
    }

    @Test
    func onGenerated_chapter_onlyAddsChaptersToLoadedStory() {
        let storyId = UUID()
        let existingStory = Story(id: storyId, scrollOffset: 120, title: "Renamed")
        let updatedStory = Story(id: storyId, title: "Old Title", chapters: [Chapter(content: "One")])

        let initialState = ReaderState.arrange(
            loadedStories: [existingStory],
            isLoading: true
        )

        var expectedState = initialState
        expectedState.isLoading = false
        expectedState.loadingStep = .idle
        expectedState.loadedStories[0].chapters = updatedStory.chapters

        let newState = readerReducer(initialState, .onGenerated(.chapter, updatedStory))

        #expect(newState == expectedState)
    }

    // MARK: - Story Loading and Management Tests

    @Test
    func loadAllStories() {
        let initialState = ReaderState.arrange(isLoading: false)

        var expectedState = initialState
        expectedState.isLoading = true

        let newState = readerReducer(initialState, .loadAllStories)

        #expect(newState == expectedState)
    }

    @Test
    func onLoadedStories() {
        let stories = [
            Story(title: "Story 1"),
            Story(title: "Story 2"),
        ]
        let initialState = ReaderState.arrange(isLoading: true, loadingStep: .writingChapter)

        var expectedState = initialState
        expectedState.loadedStories = stories
        expectedState.isLoading = false
        expectedState.loadingStep = .idle

        let newState = readerReducer(initialState, .onLoadedStories(stories))

        #expect(newState == expectedState)
    }

    @Test
    func setStory() {
        let story = Story(title: "Test Story")
        let initialState = ReaderState.arrange

        var expectedState = initialState
        expectedState.story = story

        let newState = readerReducer(initialState, .setStory(story))

        #expect(newState == expectedState)
    }

    @Test
    func setStory_nil() {
        let initialState = ReaderState.arrange(story: Story(title: "Existing Story"))

        var expectedState = initialState
        expectedState.story = nil

        let newState = readerReducer(initialState, .setStory(nil))

        #expect(newState == expectedState)
    }

    @Test
    func onDeletedStory_removesFromLoadedStories() {
        let storyIdToDelete = UUID()
        let storyToKeep = Story(title: "Keep Story")
        let storyToDelete = Story(id: storyIdToDelete, title: "Delete Story")

        let initialState = ReaderState.arrange(
            loadedStories: [storyToKeep, storyToDelete]
        )

        var expectedState = initialState
        expectedState.loadedStories = [storyToKeep]
        expectedState.deletedStoryIds = [storyIdToDelete]

        let newState = readerReducer(initialState, .onDeletedStory(storyIdToDelete))

        #expect(newState == expectedState)
    }

    @Test
    func onDeletedStory_clearsCurrentStoryIfDeleted() {
        let storyIdToDelete = UUID()
        let currentStory = Story(id: storyIdToDelete, title: "Current Story")

        let initialState = ReaderState.arrange(
            loadedStories: [currentStory],
            story: currentStory
        )

        var expectedState = initialState
        expectedState.loadedStories = []
        expectedState.story = nil
        expectedState.deletedStoryIds = [storyIdToDelete]

        let newState = readerReducer(initialState, .onDeletedStory(storyIdToDelete))

        #expect(newState == expectedState)
    }

    @Test
    func onDeletedStory_keepsCurrentStoryIfDifferentId() {
        let currentStoryId = UUID()
        let deletedStoryId = UUID()
        let currentStory = Story(id: currentStoryId, title: "Current Story")

        let initialState = ReaderState.arrange(story: currentStory)

        var expectedState = initialState
        expectedState.deletedStoryIds = [deletedStoryId]

        let newState = readerReducer(initialState, .onDeletedStory(deletedStoryId))

        #expect(newState == expectedState)
    }

    // MARK: - Character and Setting Update Tests

    @Test
    func updateMainCharacter() {
        let initialState = ReaderState.arrange(mainCharacter: "Old Character")

        var expectedState = initialState
        expectedState.mainCharacter = "New Character"

        let newState = readerReducer(initialState, .updateMainCharacter("New Character"))

        #expect(newState == expectedState)
    }

    @Test
    func updateSetting() {
        let initialState = ReaderState.arrange(setting: "Old Setting")

        var expectedState = initialState
        expectedState.setting = "New Setting"

        let newState = readerReducer(initialState, .updateSetting("New Setting"))

        #expect(newState == expectedState)
    }

    // MARK: - Story Navigation Tests

    @Test
    func updateChapterIndex_validIndex() {
        let story = Story(chapterIndex: 0, chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let initialState = ReaderState.arrange(story: story)

        var expectedState = initialState
        expectedState.story?.chapterIndex = 1
        expectedState.story?.scrollOffset = 0
        expectedState.loadedStories = [expectedState.story!]

        let newState = readerReducer(initialState, .updateChapterIndex(story, 1))

        #expect(newState == expectedState)
    }

    @Test
    func updateChapterIndex_belowZero() {
        let story = Story(chapterIndex: 2, chapters: [
            Chapter(content: ""),
        ])
        let initialState = ReaderState.arrange(story: story)

        var expectedState = initialState
        expectedState.story?.chapterIndex = 0
        expectedState.story?.scrollOffset = 0
        expectedState.loadedStories = [expectedState.story!]

        let newState = readerReducer(initialState, .updateChapterIndex(story, -1))

        #expect(newState == expectedState)
    }

    @Test
    func updateChapterIndex_aboveMaximum() {
        let story = Story(chapterIndex: 0, chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let initialState = ReaderState.arrange(story: story)

        var expectedState = initialState
        expectedState.story?.chapterIndex = 1
        expectedState.story?.scrollOffset = 0
        expectedState.loadedStories = [expectedState.story!]

        let newState = readerReducer(initialState, .updateChapterIndex(story, 5))

        #expect(newState == expectedState)
    }

    @Test
    func updateChapterIndex_differentStory() {
        let currentStory = Story(id: UUID(), chapterIndex: 0)
        let differentStory = Story(id: UUID(), chapterIndex: 0, chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let initialState = ReaderState.arrange(story: currentStory)

        var expectedState = initialState
        expectedState.loadedStories = [differentStory]
        expectedState.loadedStories[0].chapterIndex = 1
        expectedState.loadedStories[0].scrollOffset = 0

        let newState = readerReducer(initialState, .updateChapterIndex(differentStory, 1))

        #expect(newState == expectedState)
    }

    @Test
    func updateScrollOffset() {
        let storyId = UUID()
        let story = Story(id: storyId, scrollOffset: 0)
        let anotherStory = Story(title: "Another Story")

        let initialState = ReaderState.arrange(
            loadedStories: [story, anotherStory],
            story: story
        )

        var expectedState = initialState
        expectedState.story?.scrollOffset = 100.5
        if let index = expectedState.loadedStories.firstIndex(where: { $0.id == storyId }) {
            expectedState.loadedStories[index].scrollOffset = 100.5
        }

        let newState = readerReducer(initialState, .updateScrollOffset(100.5))

        #expect(newState == expectedState)
    }

    @Test
    func updateScrollOffset_noStory() {
        let initialState = ReaderState.arrange(story: nil)

        var expectedState = initialState

        let newState = readerReducer(initialState, .updateScrollOffset(100.0))

        #expect(newState == expectedState)
    }

    @Test
    func updateChapterIndex_resetsCurrentScrollOffset() {
        let newState = readerReducer(.arrange(currentScrollOffset: 80), .updateChapterIndex(Story(), 0))

        #expect(newState.currentScrollOffset == 0)
    }

    @Test
    func undoThenRedoInteractiveChapter() {
        let story = Story(chapters: [Chapter(content: "One"), Chapter(content: "Two", action: .next("Run"))])
        let initialState = ReaderState(story: story)

        let undoneState = readerReducer(initialState, .undoInteractiveChapter)

        #expect(undoneState.story?.chapters == [story.chapters[0]])
        #expect(undoneState.undoneChapters == [story.chapters[1]])
        #expect(readerReducer(undoneState, .redoInteractiveChapter) == initialState)
    }

    @Test
    func setInteractiveInputText() {
        #expect(readerReducer(ReaderState(), .setInteractiveInputText("Run")) == ReaderState(interactiveInputText: "Run"))
    }

    @Test
    func updateStoryTitle() {
        let story = Story(title: "Old")

        let newState = readerReducer(.arrange(story: story), .updateStoryTitle(story, "New"))

        #expect(newState.story?.title == "New")
    }

    @Test
    func confirmThenCancelDeleteStory() {
        let story = Story()

        let confirmingState = readerReducer(.arrange, .confirmDeleteStory(story))

        #expect(confirmingState == .arrange(storyPendingDeletion: story))
        #expect(readerReducer(confirmingState, .cancelDeleteStory) == ReaderState())
    }

    @Test
    func reuseStoryDetails() {
        let newState = readerReducer(.arrange, .reuseStoryDetails(Story(mainCharacter: "Ada", setting: "London")))

        #expect(newState == .arrange(mainCharacter: "Ada", setting: "London", showStoryForm: true))
    }

    // MARK: - Settings and UI State Tests

    @Test(arguments: [
        (ReaderAction.updatePerspective(.firstPerson), SettingsState(perspective: .firstPerson)),
        (.setInteractiveMode(.interactive), SettingsState(storyMode: .interactive)),
        (.setSentenceCount(7), SettingsState(sentenceCount: 7)),
    ])
    func changeStorySetting(action: ReaderAction, expected: SettingsState) {
        #expect(readerReducer(.arrange, action) == .arrange(settingsState: expected))
    }

    @Test
    func refreshSettings() {
        let newSettings = SettingsState()
        let initialState = ReaderState.arrange

        var expectedState = initialState
        expectedState.settingsState = newSettings

        let newState = readerReducer(initialState, .refreshSettings(newSettings))

        #expect(newState == expectedState)
    }

    @Test(arguments: [
        true,
        false
    ])
    func setShowStoryForm(boolValue: Bool) {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.showStoryForm = boolValue

        let newState = readerReducer(
            initialState,
            .setShowStoryForm(boolValue)
        )
        #expect(newState == expectedState)
    }

    @Test(arguments: [
        ReaderField.mainCharacter,
        ReaderField.settingDetails,
        nil
    ])
    func setFocusedField(field: ReaderField?) {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.focusedField = field

        let newState = readerReducer(
            initialState,
            .setFocusedField(field)
        )
        #expect(newState == expectedState)
    }

    // MARK: - Error Handling Tests

    @Test
    func failedToCreateChapter() {
        let retryAction = ReaderAction.generate(.chapter, Story(title: "Test"))
        let initialState = ReaderState.arrange(
            isLoading: true,
            loadingStep: .writingChapter
        )

        var expectedState = initialState
        expectedState.isLoading = false
        expectedState.loadingStep = .idle
        expectedState.failedGenerationAction = retryAction

        let newState = readerReducer(initialState, .failedToCreateChapter(retryAction))

        #expect(newState == expectedState)
    }

    @Test
    func dismissGenerationError() {
        let initialState = ReaderState.arrange(failedGenerationAction: .createSequel)

        #expect(readerReducer(initialState, .dismissGenerationError) == ReaderState())
    }

    @Test
    func failedToLoadStories() {
        let initialState = ReaderState.arrange(
            isLoading: true,
            loadingStep: .preparingNarrative
        )

        var expectedState = initialState
        expectedState.isLoading = false
        expectedState.loadingStep = .idle

        let newState = readerReducer(initialState, .failedToLoadStories)

        #expect(newState == expectedState)
    }

    @Test(arguments: [
        true,
        false
    ])
    func setShowSubscriptionSheet(boolValue: Bool) {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.showSubscriptionSheet = boolValue

        let newState = readerReducer(
            initialState,
            .setShowSubscriptionSheet(boolValue)
        )
        #expect(newState == expectedState)
    }

    @Test(arguments: [true, false])
    func setShowSubscriptionSheet_whileGenerating_keepsLoading(show: Bool) {
        let initialState = ReaderState.arrange(isLoading: true, loadingStep: .writingChapter)

        let newState = readerReducer(initialState, .setShowSubscriptionSheet(show))

        #expect(newState == .arrange(isLoading: true, loadingStep: .writingChapter, showSubscriptionSheet: show))
    }

    @Test
    func setShowSubscriptionSheet_requestRefused_stopsLoading() {
        let initialState = ReaderState.arrange(isLoading: true)

        let newState = readerReducer(initialState, .setShowSubscriptionSheet(true))

        #expect(newState == .arrange(showSubscriptionSheet: true))
    }

    // MARK: - Selected Story for Details Tests

    @Test
    func setSelectedStoryForDetails_withStory() {
        let story = Story(title: "Test Story")
        let initialState = ReaderState.arrange

        var expectedState = initialState
        expectedState.selectedStoryForDetails = story

        let newState = readerReducer(initialState, .setSelectedStoryForDetails(story))

        #expect(newState == expectedState)
    }

    @Test
    func setSelectedStoryForDetails_withNil() {
        let initialStory = Story(title: "Initial Story")
        let initialState = ReaderState.arrange(selectedStoryForDetails: initialStory)

        var expectedState = initialState
        expectedState.selectedStoryForDetails = nil

        let newState = readerReducer(initialState, .setSelectedStoryForDetails(nil))

        #expect(newState == expectedState)
    }

    // MARK: - UI State Tests

    @Test(arguments: [
        MenuStatus.closed,
        MenuStatus.storyOpen,
        MenuStatus.settingsOpen
    ])
    func setMenuStatus(status: MenuStatus) {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.menuStatus = status

        let newState = readerReducer(
            initialState,
            .setMenuStatus(status)
        )
        #expect(newState == expectedState)
    }

    @Test
    func setDragOffset() {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.dragOffset = 150.5

        let newState = readerReducer(
            initialState,
            .setDragOffset(150.5)
        )
        #expect(newState == expectedState)
    }

    @Test(arguments: [true, false])
    func setIsSequelMode(value: Bool) {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.isSequelMode = value

        let newState = readerReducer(
            initialState,
            .setIsSequelMode(value)
        )
        #expect(newState == expectedState)
    }

    @Test
    func setCurrentScrollOffset() {
        let initialState = ReaderState.arrange
        var expectedState = initialState
        expectedState.currentScrollOffset = 500.0

        let newState = readerReducer(
            initialState,
            .setCurrentScrollOffset(500.0)
        )
        #expect(newState == expectedState)
    }

    // MARK: - canCreateChapter Computed Property Tests

    @Test
    func canCreateChapter_noStory_returnsTrue() {
        let state = ReaderState.arrange(story: nil)
        #expect(state.canCreateChapter == true)
    }

    @Test
    func canCreateChapter_subscribedUser_returnsTrue() {
        let story = Story(chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let state = ReaderState.arrange(
            story: story,
            settingsState: SettingsState(isSubscribed: true)
        )
        #expect(state.canCreateChapter == true)
    }

    @Test
    func canCreateChapter_unsubscribedUser_lessThan2Chapters_returnsTrue() {
        let story = Story(chapters: [
            Chapter(content: ""),
        ])
        let state = ReaderState.arrange(
            story: story,
            settingsState: SettingsState(isSubscribed: false)
        )
        #expect(state.canCreateChapter == true)
    }

    @Test
    func canCreateChapter_unsubscribedUser_exactly2Chapters_returnsFalse() {
        let story = Story(chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let state = ReaderState.arrange(
            story: story,
            settingsState: SettingsState(isSubscribed: false)
        )
        #expect(state.canCreateChapter == false)
    }

    @Test
    func canCreateChapter_unsubscribedUser_moreThan2Chapters_returnsFalse() {
        let story = Story(chapters: [
            Chapter(content: ""),
            Chapter(content: ""),
            Chapter(content: ""),
            Chapter(content: ""),
        ])
        let state = ReaderState.arrange(
            story: story,
            settingsState: SettingsState(isSubscribed: false)
        )
        #expect(state.canCreateChapter == false)
    }

    // MARK: - Middleware-handled Actions

    @Test
    func deleteStory_noStateChange() {
        let initialState = ReaderState.arrange
        let storyId = UUID()

        var expectedState = initialState

        let newState = readerReducer(initialState, .deleteStory(storyId))

        #expect(newState == expectedState)
    }

    @Test
    func saveStory_noStateChange() {
        let story = Story(title: "Test Story")
        let initialState = ReaderState.arrange(story: story)

        var expectedState = initialState

        let newState = readerReducer(initialState, .saveStory(story))

        #expect(newState == expectedState)
    }
}
