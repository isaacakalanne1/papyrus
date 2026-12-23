//
//  ContentStateTests.swift
//  ReaderTests
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Foundation
@testable import Reader
import Testing
import TextGeneration

@Suite("ContentState Tests")
struct ContentStateTests {
    @Test("Welcome state should not have story")
    func welcomeState() {
        let welcomeState = ContentState.welcome

        #expect(!welcomeState.hasStory)
    }

    @Test("Story state should have story")
    func storyState() {
        let story = Story.arrange
        let storyState = ContentState.story(story)

        #expect(storyState.hasStory)
    }

    @Test("Story state with specific story should extract correctly")
    func storyStateWithSpecificStory() {
        let id = UUID()
        let story = Story.arrange(
            id: id,
            mainCharacter: "Test Character",
            setting: "Test Setting",
            chapterIndex: 0,
            maxNumberOfChapters: 5,
            scrollOffset: 0,
            title: "Test Story",
            chapters: [
                Chapter.arrange(content: "Test content"),
            ]
        )
        let storyState = ContentState.story(story)

        #expect(storyState.hasStory)

        switch storyState {
        case .welcome:
            Issue.record("Expected story state, got welcome")
        case let .story(extractedStory):
            #expect(extractedStory.id == id)
            #expect(extractedStory.title == "Test Story")
            #expect(extractedStory.mainCharacter == "Test Character")
        case .interactiveStory:
            Issue.record("Expected story state, got interactiveStory")
        }
    }

    @Test("Content state equality comparison")
    func contentStateEquality() {
        let story1 = Story.arrange
        let story2 = Story.arrange

        #expect(ContentState.welcome.hasStory == ContentState.welcome.hasStory)
        #expect(ContentState.story(story1).hasStory == ContentState.story(story2).hasStory)
        #expect(ContentState.welcome.hasStory != ContentState.story(story1).hasStory)
    }
}
