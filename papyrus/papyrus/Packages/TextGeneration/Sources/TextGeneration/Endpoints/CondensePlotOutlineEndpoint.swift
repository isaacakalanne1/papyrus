import Foundation

struct CondensePlotOutlineEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a master story analyst. Distill story outlines into precise, compelling loglines. Output only the requested sentences with no preamble, labels, or markdown."
    }

    var userPrompt: String {
        """
        Distill the following plot outline into exactly 3–5 sentences that capture: the genre, the protagonist and their core motivation, the central conflict, the stakes, and the thematic resolution.

        Output only the sentences — no preamble, no labels, no markdown.

        Plot outline:
        \(story.plotOutline)
        """
    }

    func apply(_ reply: String, to story: inout Story) {
        story.plotSummary = reply.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
