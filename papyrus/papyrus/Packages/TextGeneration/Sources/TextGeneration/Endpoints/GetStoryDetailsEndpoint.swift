import Foundation

struct GetStoryDetailsEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a story titling expert and a precise data extraction assistant. Output only valid JSON with no markdown formatting, code blocks, or additional text."
    }

    var userPrompt: String {
        """
        Based on the following chapter breakdown, create a JSON object with exactly two fields:
        - "title": a string containing a compelling title for the story
        - "chapters": an array with one element for every chapter in the breakdown, in order. Each element must have exactly two fields:
          - "chapterNumber": an integer representing the chapter number
          - "summary": a string containing a concise summary of that chapter

        Output only valid JSON — no markdown, no code fences, no explanation. The output must start with { and end with }.

        Chapter breakdown:
        \(story.chaptersBreakdown)
        """
    }

    func apply(_ reply: String, to story: inout Story) throws {
        let details = try JSONDecoder().decode(StoryDetails.self, from: Data(reply.utf8))
        story.chapterSummaries = details.chapters
        story.maxNumberOfChapters = details.chapters.count
        if story.title.isEmpty {
            story.title = details.title.trimmingCharacters(in: .whitespacesAndNewlines)
        }
    }
}

private struct StoryDetails: Decodable {
    let title: String
    let chapters: [ChapterSummary]
}
