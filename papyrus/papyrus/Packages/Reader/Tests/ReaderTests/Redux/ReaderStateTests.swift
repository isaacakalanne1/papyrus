//
//  ReaderStateTests.swift
//  ReaderTests
//
//  Created by Isaac Akalanne on 04/10/2025.
//

@testable import Reader
import Settings
import Testing
import TextGeneration

@Suite("ReaderState Tests")
struct ReaderStateTests {
    @Test("Initial state should have default values")
    func initialState() {
        let state = ReaderState()

        #expect(state.mainCharacter == "")
        #expect(state.setting == "")
        #expect(state.loadedStories.isEmpty)
        #expect(state.story == nil)
        #expect(state.sequelStory == nil)
        #expect(!state.isLoading)
        #expect(state.loadingStep == .idle)
        #expect(!state.showStoryForm)
        #expect(!state.showSubscriptionSheet)
        #expect(state.selectedStoryForDetails == nil)
        #expect(state.focusedField == nil)
    }

    @Test("Custom initialization should set all properties")
    func customInitialization() {
        let stories = [Story.arrange]
        let story = Story.arrange
        let settingsState = SettingsState()

        let state = ReaderState(
            mainCharacter: "Test Character",
            setting: "Test Setting",
            loadedStories: stories,
            story: story,
            sequelStory: story,
            isLoading: true,
            loadingStep: .creatingPlotOutline,
            settingsState: settingsState,
            showStoryForm: true,
            showSubscriptionSheet: true,
            selectedStoryForDetails: story,
            focusedField: .mainCharacter
        )

        #expect(state.mainCharacter == "Test Character")
        #expect(state.setting == "Test Setting")
        #expect(state.loadedStories.count == 1)
        #expect(state.story != nil)
        #expect(state.sequelStory != nil)
        #expect(state.isLoading)
        #expect(state.loadingStep == .creatingPlotOutline)
        #expect(state.showStoryForm)
        #expect(state.showSubscriptionSheet)
        #expect(state.selectedStoryForDetails != nil)
        #expect(state.focusedField == .mainCharacter)
    }

    @Test("Can create chapter without story")
    func canCreateChapterWithoutStory() {
        let state = ReaderState()

        #expect(state.canCreateChapter)
    }

    @Test("Can create chapter with subscription")
    func canCreateChapterWithSubscription() {
        var settingsState = SettingsState()
        settingsState.isSubscribed = true
        let story = Story.arrange(chapters: [
            Chapter.arrange,
            Chapter.arrange,
            Chapter.arrange,
        ])
        let state = ReaderState(
            story: story,
            settingsState: settingsState
        )

        #expect(state.canCreateChapter)
    }

    @Test("Can create chapter without subscription under limit")
    func canCreateChapterWithoutSubscriptionUnderLimit() {
        var settingsState = SettingsState()
        settingsState.isSubscribed = false
        let story = Story.arrange(chapters: [Chapter.arrange])
        let state = ReaderState(
            story: story,
            settingsState: settingsState
        )

        #expect(state.canCreateChapter)
    }

    @Test("Cannot create chapter without subscription over limit")
    func cannotCreateChapterWithoutSubscriptionOverLimit() {
        var settingsState = SettingsState()
        settingsState.isSubscribed = false
        let story = Story.arrange(chapters: [
            Chapter.arrange,
            Chapter.arrange,
        ])
        let state = ReaderState(
            story: story,
            settingsState: settingsState
        )

        #expect(!state.canCreateChapter)
    }

    @Test("Content state should be welcome for empty state")
    func contentStateWelcome() {
        let state = ReaderState()

        switch state.contentState {
        case .welcome:
            break
        case .story, .interactiveStory:
            Issue.record("Expected welcome state")
        }
    }

    @Test("Content state should be welcome for story with empty chapters")
    func contentStateWelcomeWithEmptyStory() {
        let emptyStory = Story.arrange(chapters: [])
        let state = ReaderState(story: emptyStory)

        switch state.contentState {
        case .welcome:
            break
        case .story, .interactiveStory:
            Issue.record("Expected welcome state for story with no chapters")
        }
    }

    @Test("Content state should be welcome for invalid chapter index")
    func contentStateWelcomeWithInvalidChapterIndex() {
        let story = Story.arrange(
            chapterIndex: 1,
            chapters: [Chapter.arrange]
        )
        let state = ReaderState(story: story)

        switch state.contentState {
        case .welcome:
            break
        case .story, .interactiveStory:
            Issue.record("Expected welcome state for invalid chapter index")
        }
    }

    @Test("Content state should be story for valid story")
    func contentStateStory() {
        let story = Story.arrange(
            chapterIndex: 0,
            chapters: [Chapter.arrange, Chapter.arrange]
        )
        let state = ReaderState(story: story)

        switch state.contentState {
        case .welcome:
            Issue.record("Expected story state")
        case let .story(extractedStory):
            #expect(extractedStory.id == story.id)
            #expect(extractedStory.chapters.count == 2)
            #expect(extractedStory.chapterIndex == 0)
        case .interactiveStory:
            Issue.record("Expected story state, got interactiveStory")
        }
    }

    @Test("Loading step enum should be equatable",
          arguments: [LoadingStep.idle, .identifyingTheme, .creatingPlotOutline, .condensingPlotOutline,
                      .creatingChapterBreakdown, .parsingChapterSummaries, .analyzingStructure,
                      .preparingNarrative, .writingChapter])
    func loadingStepEnum(step: LoadingStep) {
        #expect(step == step)
    }

    @Test("Different loading steps should not be equal")
    func loadingStepInequality() {
        #expect(LoadingStep.idle != LoadingStep.creatingPlotOutline)
        #expect(LoadingStep.writingChapter != LoadingStep.idle)
    }

    @Test("State equality should work correctly")
    func stateEquality() {
        let state1 = ReaderState(mainCharacter: "Test", setting: "Setting")
        let state2 = ReaderState(mainCharacter: "Test", setting: "Setting")
        let state3 = ReaderState(mainCharacter: "Different", setting: "Setting")

        #expect(state1 == state2)
        #expect(state1 != state3)
    }

    @Test("ReaderField enum should be equatable",
          arguments: [ReaderField.mainCharacter, .settingDetails])
    func readerFieldEnum(field: ReaderField) {
        #expect(field == field)
    }

    @Test("Different reader fields should not be equal")
    func readerFieldInequality() {
        #expect(ReaderField.mainCharacter != ReaderField.settingDetails)
    }
}
