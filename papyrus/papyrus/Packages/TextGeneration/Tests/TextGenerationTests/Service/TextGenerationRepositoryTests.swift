//
//  TextGenerationRepositoryTests.swift
//  TextGeneration
//

import Foundation
import SDNetworkCore
import Testing
@testable import TextGeneration

struct TextGenerationRepositoryTests {
    private let story = Story(
        mainCharacter: "Ada",
        setting: "London",
        plotOutline: "Outline",
        chaptersBreakdown: "Breakdown",
        chapterSummaries: [
            ChapterSummary(chapterNumber: 1, summary: "Departure"),
            ChapterSummary(chapterNumber: 2, summary: "Arrival"),
        ],
        chapters: [Chapter(content: "Chapter one")]
    )

    private func repository(replying reply: String) -> TextGenerationRepository {
        TextGenerationRepository(networkCore: StubNetworkCore(reply: .success(reply)))
    }

    // MARK: - Replies kept as written

    @Test
    func createStoryTheme_storesTheme() async throws {
        var expected = story
        expected.themeDescription = " Hope\n"

        #expect(try await repository(replying: " Hope\n").createStoryTheme(story: story) == expected)
    }

    @Test
    func createPlotOutline_replacesOutline() async throws {
        var expected = story
        expected.plotOutline = " New outline\n"

        #expect(try await repository(replying: " New outline\n").createPlotOutline(story: story) == expected)
    }

    @Test
    func createSequelPlotOutline_changesTheSequelNotThePreviousStory() async throws {
        let sequel = Story(mainCharacter: "Grace")
        var expected = sequel
        expected.plotOutline = "Sequel outline"

        let result = try await repository(replying: "Sequel outline")
            .createSequelPlotOutline(story: sequel, previousStory: story)

        #expect(result == expected)
    }

    @Test
    func createChapterBreakdown_replacesBreakdown() async throws {
        var expected = story
        expected.chaptersBreakdown = "New breakdown"

        #expect(try await repository(replying: "New breakdown").createChapterBreakdown(story: story) == expected)
    }

    @Test
    func createChapter_addsChapterAfterExistingOnes() async throws {
        let result = try await repository(replying: "Chapter two").createChapter(story: story)

        #expect(result.chapters.map(\.content) == ["Chapter one", "Chapter two"])
    }

    // MARK: - Trimmed replies

    @Test
    func condensePlotOutline_trimsSummary() async throws {
        var expected = story
        expected.plotSummary = "A summary."

        #expect(try await repository(replying: "\n A summary. \n").condensePlotOutline(story: story) == expected)
    }

    @Test
    func getChapterTitle_trimsTitle() async throws {
        var expected = story
        expected.title = "The Engine"

        #expect(try await repository(replying: "\n The Engine \n").getChapterTitle(story: story) == expected)
    }

    // MARK: - Chapter count

    @Test(arguments: [
        ("12", 12),
        (" 12\n", 12),
        ("There are 42 chapters in 3 acts.", 42),
        ("**15**", 15),
        ("I can't tell", 0),
        ("", 0),
    ])
    func getStoryDetails_readsFirstNumberInReply(reply: String, expectedCount: Int) async throws {
        let result = try await repository(replying: reply).getStoryDetails(story: story)

        #expect(result.maxNumberOfChapters == expectedCount)
    }

    // MARK: - Chapter summaries

    @Test
    func parseChapterSummaries_replacesSummaries() async throws {
        let reply = #"[{"chapterNumber": 1, "summary": "The quest"}, {"chapterNumber": 2, "summary": "The return"}]"#

        let result = try await repository(replying: reply).parseChapterSummaries(story: story)

        #expect(result.chapterSummaries == [
            ChapterSummary(chapterNumber: 1, summary: "The quest"),
            ChapterSummary(chapterNumber: 2, summary: "The return"),
        ])
    }

    @Test
    func parseChapterSummaries_invalidJSON_throws() async {
        await #expect(throws: DecodingError.self) {
            try await repository(replying: "Here are your chapters!").parseChapterSummaries(story: story)
        }
    }

    // MARK: - Interactive paragraphs

    @Test
    func generateParagraph_fillsPendingChapter() async throws {
        var pending = story
        pending.chapters.append(Chapter(action: .next("Open the door")))
        var expected = pending
        expected.chapters[1].content = "The door creaks."

        let result = try await repository(replying: "The door creaks.").generateParagraph(story: pending, sentenceCount: 2)

        #expect(result == expected)
    }

    @Test
    func generateParagraph_noChapters_startsFirstChapter() async throws {
        let result = try await repository(replying: "It began.").generateParagraph(story: Story(), sentenceCount: 2)

        #expect(result.chapters.map(\.content) == ["It began."])
    }

    // MARK: - Failures

    @Test
    func networkFailure_isPassedOn() async {
        let repository = TextGenerationRepository(networkCore: StubNetworkCore(reply: .failure(URLError(.timedOut))))

        await #expect(throws: URLError(.timedOut)) {
            try await repository.createStoryTheme(story: story)
        }
    }
}

private struct StubNetworkCore: SDNetworkCoreProtocol {
    let reply: Result<String, URLError>

    func requestContent<E: Endpoint>(_: E) async throws -> String where E.Response == OpenRouterResponse {
        try reply.get()
    }
}
