import Foundation
import SDNetworkCore

public protocol TextGenerationRepositoryProtocol: Sendable {
    func createStoryTheme(story: Story) async throws -> Story
    func createPlotOutline(story: Story) async throws -> Story
    func condensePlotOutline(story: Story) async throws -> Story
    func createSequelPlotOutline(story: Story, previousStory: Story) async throws -> Story
    func createChapterBreakdown(story: Story) async throws -> Story
    func getStoryDetails(story: Story) async throws -> Story
    func getChapterTitle(story: Story) async throws -> Story
    func createChapter(story: Story) async throws -> Story
    func parseChapterSummaries(story: Story) async throws -> Story
    func generateParagraph(story: Story, sentenceCount: Int) async throws -> Story
}

public struct TextGenerationRepository: TextGenerationRepositoryProtocol {
    private let networkCore: SDNetworkCoreProtocol

    public init(
        networkCore: SDNetworkCoreProtocol = SDNetworkCore()
    ) {
        self.networkCore = networkCore
    }

    public func createStoryTheme(story: Story) async throws -> Story {
        try await generate(CreateStoryThemeEndpoint(story: story))
    }

    public func createPlotOutline(story: Story) async throws -> Story {
        try await generate(CreatePlotOutlineEndpoint(story: story))
    }

    public func condensePlotOutline(story: Story) async throws -> Story {
        try await generate(CondensePlotOutlineEndpoint(story: story))
    }

    public func createSequelPlotOutline(story: Story, previousStory: Story) async throws -> Story {
        try await generate(CreateSequelPlotOutlineEndpoint(story: story, previousStory: previousStory))
    }

    public func createChapterBreakdown(story: Story) async throws -> Story {
        try await generate(CreateChapterBreakdownEndpoint(story: story))
    }

    public func getStoryDetails(story: Story) async throws -> Story {
        try await generate(GetStoryDetailsEndpoint(story: story))
    }

    public func getChapterTitle(story: Story) async throws -> Story {
        try await generate(GetChapterTitleEndpoint(story: story))
    }

    public func createChapter(story: Story) async throws -> Story {
        try await generate(CreateChapterEndpoint(story: story))
    }

    public func parseChapterSummaries(story: Story) async throws -> Story {
        try await generate(ParseChapterSummariesEndpoint(story: story))
    }

    public func generateParagraph(story: Story, sentenceCount: Int) async throws -> Story {
        try await generate(GenerateParagraphEndpoint(story: story, sentenceCount: sentenceCount))
    }

    private func generate(_ endpoint: some StoryEndpoint) async throws -> Story {
        let reply = try await networkCore.requestContent(endpoint)
        var story = endpoint.story
        try endpoint.apply(reply, to: &story)
        return story
    }
}
