import Foundation

struct ParseChapterSummariesEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a precise data extraction assistant. Output only valid JSON with no markdown formatting, code blocks, or additional text."
    }

    var userPrompt: String {
        """
        Parse the following chapter breakdown into a JSON array. Each element must have exactly two fields:
        - "chapterNumber": an integer representing the chapter number
        - "summary": a string containing a concise summary of that chapter

        Output only valid JSON — no markdown, no code fences, no explanation. The output must start with [ and end with ].

        Chapter breakdown:
        \(story.chaptersBreakdown)
        """
    }

    func apply(_ reply: String, to story: inout Story) throws {
        story.chapterSummaries = try JSONDecoder().decode([ChapterSummary].self, from: Data(reply.utf8))
    }
}
