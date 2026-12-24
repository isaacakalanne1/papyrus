//
//  StoryLibraryEffectsTests.swift
//  ReaderTests
//

@testable import Reader
import ReaderMocks
import Testing
import TextGeneration

struct StoryLibraryEffectsTests {
    @Test
    func rename_savesStoryWithNewTitleOnly() {
        let story = Story(mainCharacter: "Ada", title: "Old")
        var expected = story
        expected.title = "New"

        let result = StoryLibraryEffects(environment: MockReaderEnvironment()).rename(story, to: "New")

        #expect(result == .saveStory(expected))
    }
}
