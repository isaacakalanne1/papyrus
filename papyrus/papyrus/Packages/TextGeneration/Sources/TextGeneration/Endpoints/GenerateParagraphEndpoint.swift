import Foundation

struct GenerateParagraphEndpoint: StoryEndpoint {
    let story: Story
    let sentenceCount: Int

    var model: String {
        "deepseek/deepseek-v3.2"
    }

    var reasoning: OpenRouterReasoning? {
        nil
    }

    var systemPrompt: String {
        "You are an acclaimed interactive fiction author with a gift for immersive, concise prose. Your job is to continue a story in response to the player's action, writing exactly \(sentenceLabel) of narrative. Do not include chapter headings, labels, or meta-commentary. Write only the paragraph."
    }

    var userPrompt: String {
        let priorChapters = story.chapters.dropLast()
        let pendingChapter = story.chapters.last

        var prompt = """
        You are writing an interactive fiction story.

        **Character:** \(story.mainCharacter)
        **Setting:** \(story.setting)
        **Narrative Perspective:** \(story.perspective.promptDescription)
        """

        if !priorChapters.isEmpty {
            let priorText = priorChapters.map { $0.content }.joined(separator: "\n\n")
            prompt += "\n\n**Story so far:**\n\(priorText)"
        }

        if let action = pendingChapter?.action {
            prompt += "\n\n**Player action:** \(action.promptDescription)"
        }

        prompt += "\n\nContinue the story naturally with exactly \(sentenceLabel). Do not include chapter headings."

        return prompt
    }

    /// The player's action has already added an empty chapter for this paragraph to fill.
    func apply(_ reply: String, to story: inout Story) {
        if story.chapters.isEmpty {
            story.chapters.append(Chapter(content: reply))
        } else {
            story.chapters[story.chapters.count - 1].content = reply
        }
    }

    // MARK: - Private

    private var sentenceLabel: String {
        sentenceCount == 1 ? "1 sentence" : "\(sentenceCount) sentences"
    }
}
