//
//  StorySequelTests.swift
//  ReaderTests
//

import Foundation
@testable import Reader
import Testing
import TextGeneration

struct StorySequelTests {
    @Test
    func makeSequel_startsAnUnwrittenStoryLinkedToTheOriginal() {
        let firstStoryId = UUID()
        let original = Story(
            mainCharacter: "Ada",
            setting: "London",
            chapterIndex: 1,
            maxNumberOfChapters: 2,
            scrollOffset: 50,
            prequelIds: [firstStoryId],
            sequelIds: [UUID()],
            title: "Original",
            chapters: [Chapter(content: "One"), Chapter(content: "Two")],
            perspective: .thirdPerson
        )

        let sequel = original.makeSequel(mainCharacter: "Grace", setting: "Paris", perspective: .firstPerson)

        #expect(sequel.id != original.id)
        #expect(sequel == Story(
            id: sequel.id,
            mainCharacter: "Grace",
            setting: "Paris",
            prequelIds: [firstStoryId, original.id],
            perspective: .firstPerson
        ))
    }
}
