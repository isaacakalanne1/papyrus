import Foundation
import SDNetworkCore

/// One request to the AI about a story: what to ask, and how the reply changes the story.
protocol StoryEndpoint: Endpoint where Response == OpenRouterResponse {
    var story: Story { get }
    var systemPrompt: String { get }
    var userPrompt: String { get }
    var model: String { get }
    var reasoning: OpenRouterReasoning? { get }

    func apply(_ reply: String, to story: inout Story) throws
}

extension StoryEndpoint {
    var model: String {
        OpenRouterRequest.defaultModel
    }

    var reasoning: OpenRouterReasoning? {
        OpenRouterReasoning()
    }

    var path: String {
        "/api/v1/chat/completions"
    }

    var body: Data? {
        OpenRouterRequest(
            model: model,
            messages: [
                OpenRouterMessage(role: "system", content: systemPrompt),
                OpenRouterMessage(role: "user", content: userPrompt),
            ],
            reasoning: reasoning
        ).toData()
    }
}
