import Foundation

struct GetStoryDetailsEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a story analysis expert. Count the total number of chapters in a chapter breakdown and return only the integer number."
    }

    var userPrompt: String {
        """
        Analyze the following chapter breakdown and return ONLY the total number of chapters as an integer (e.g., just "12" or "15"):

        Chapter Breakdown:
        \(story.chaptersBreakdown)
        """
    }

    var reasoning: OpenRouterReasoning? {
        nil
    }

    func apply(_ reply: String, to story: inout Story) {
        let numbers = reply.components(separatedBy: .decimalDigits.inverted).compactMap { Int($0) }
        story.maxNumberOfChapters = numbers.first ?? 0
    }
}
