import Foundation

struct GetChapterTitleEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a creative story titling expert. Generate a compelling title for a story based on its details."
    }

    var userPrompt: String {
        if !story.plotOutline.isEmpty {
            return """
            Based on the following story details, respond with the story title:

            **Plot Outline:** \(story.plotOutline)
            """
        } else {
            return """
            Based on the following story details, respond with the story title:

            **Main Character:** \(story.mainCharacter)
            **Setting:** \(story.setting)
            **Perspective:** \(story.perspective.promptDescription)
            **First paragraph:** \(story.chapters.first?.content ?? "")
            """
        }
    }

    var reasoning: OpenRouterReasoning? {
        nil
    }

    func apply(_ reply: String, to story: inout Story) {
        story.title = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
