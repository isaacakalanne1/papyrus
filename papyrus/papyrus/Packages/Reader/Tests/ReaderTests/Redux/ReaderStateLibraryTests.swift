//
//  ReaderStateLibraryTests.swift
//  ReaderTests
//

@testable import Reader
import ReaderMocks
import Settings
import Testing
import TextGeneration

struct ReaderStateLibraryTests {
    private let story = Story(title: "Story")
    private let otherStory = Story(title: "Other")

    @Test
    func openStory_restoresItsScrollOffsetAndForgetsUndoneChapters() {
        let story = Story(scrollOffset: 120)
        var state = ReaderState(undoneChapters: [Chapter(content: "Undone")], currentScrollOffset: 40)

        state.openStory(story)

        #expect(state == ReaderState(story: story, currentScrollOffset: 120))
    }

    @Test
    func openStory_nil_closesStoryAndResetsScrollOffset() {
        var state = ReaderState(story: story, currentScrollOffset: 40)

        state.openStory(nil)

        #expect(state == ReaderState())
    }

    @Test
    func updateStory_replacesOpenAndLoadedCopies() {
        var state = ReaderState(loadedStories: [otherStory, story], story: story, sequelStory: otherStory)
        let updatedStory = Story(id: story.id, title: "Updated")

        state.updateStory(updatedStory)

        #expect(state == ReaderState(
            loadedStories: [otherStory, updatedStory],
            story: updatedStory,
            sequelStory: otherStory
        ))
    }

    @Test
    func updateStory_replacesSequel() {
        var state = ReaderState(loadedStories: [story], story: story, sequelStory: otherStory)
        let updatedSequel = Story(id: otherStory.id, title: "Updated")

        state.updateStory(updatedSequel)

        #expect(state == ReaderState(
            loadedStories: [story, updatedSequel],
            story: story,
            sequelStory: updatedSequel
        ))
    }

    @Test
    func updateStory_deletedStory_isIgnored() {
        var state = ReaderState(loadedStories: [otherStory])
        state.deletedStoryIds = [story.id]
        let expectedState = state

        state.updateStory(story)

        #expect(state == expectedState)
    }

    @Test
    func renameStory_renamesEveryCopy() {
        var state = ReaderState(loadedStories: [otherStory, story], story: story, selectedStoryForDetails: story)
        let renamedStory = Story(id: story.id, title: "Renamed")

        state.renameStory(withId: story.id, to: "Renamed")

        #expect(state == ReaderState(
            loadedStories: [otherStory, renamedStory],
            story: renamedStory,
            selectedStoryForDetails: renamedStory
        ))
    }

    @Test
    func renameStory_unknownStory_changesNothing() {
        let initialState = ReaderState(loadedStories: [story], story: story, selectedStoryForDetails: story)
        var state = initialState

        state.renameStory(withId: otherStory.id, to: "Renamed")

        #expect(state == initialState)
    }

    @Test
    func removeStory_closesItAndRemembersTheDeletion() {
        var state = ReaderState(loadedStories: [story, otherStory], story: story, storyPendingDeletion: story)
        var expectedState = ReaderState(loadedStories: [otherStory])
        expectedState.deletedStoryIds = [story.id]

        state.removeStory(withId: story.id)

        #expect(state == expectedState)
    }

    @Test
    func reuseDetails_fillsInAndOpensTheStoryForm() {
        let story = Story(mainCharacter: "Ada", setting: "London", perspective: .firstPerson, mode: .interactive)
        var state = ReaderState(selectedStoryForDetails: story)

        state.reuseDetails(of: story)

        #expect(state == ReaderState(
            mainCharacter: "Ada",
            setting: "London",
            settingsState: SettingsState(perspective: .firstPerson, storyMode: .interactive),
            showStoryForm: true
        ))
    }
}
