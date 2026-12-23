//
//  GetChapterTitleEndpointTests.swift
//  TextGeneration
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Foundation
import SDNetworkCore
import Testing
@testable import TextGeneration

class GetChapterTitleEndpointTests {
    // MARK: - Initialization Tests

    @Test
    func initialization() {
        let story = Story(plotOutline: "Test plot outline")
        let endpoint = GetChapterTitleEndpoint(story: story)

        #expect(endpoint.story.plotOutline == "Test plot outline")
    }

    // MARK: - Path Tests

    @Test
    func path() {
        let story = Story()
        let endpoint = GetChapterTitleEndpoint(story: story)

        #expect(endpoint.path == "/api/v1/chat/completions")
    }

    // MARK: - Body Tests

    @Test
    func body_createsValidData() {
        let story = Story(plotOutline: "A hero's journey through magical lands")
        let endpoint = GetChapterTitleEndpoint(story: story)

        let bodyData = endpoint.body

        #expect(bodyData != nil)
        #expect(bodyData!.count > 0)
    }

    @Test
    func body_containsCorrectJSON() throws {
        let story = Story(mainCharacter: "Ada", setting: "Victorian London", chapters: [Chapter(content: "It began.")])
        let endpoint = GetChapterTitleEndpoint(story: story)

        let bodyData = endpoint.body
        #expect(bodyData != nil)

        let json = try JSONSerialization.jsonObject(with: bodyData!) as? [String: Any]
        #expect(json != nil)

        #expect(json?["model"] as? String == "x-ai/grok-4.20")

        let messages = json?["messages"] as? [[String: Any]]
        #expect(messages?.count == 2)

        let systemMessage = messages?[0]
        #expect(systemMessage?["role"] as? String == "system")
        let systemContent = systemMessage?["content"] as? String
        #expect(systemContent?.contains("creative story titling expert") == true)

        let userMessage = messages?[1]
        #expect(userMessage?["role"] as? String == "user")
        let userContent = userMessage?["content"] as? String
        #expect(userContent?.contains("**Main Character:** Ada") == true)
        #expect(userContent?.contains("**Setting:** Victorian London") == true)
        #expect(userContent?.contains("**First paragraph:** It began.") == true)
    }

    @Test
    func body_doesNotIncludeReasoning() throws {
        let story = Story(plotOutline: "Test plot")
        let endpoint = GetChapterTitleEndpoint(story: story)

        let bodyData = endpoint.body
        #expect(bodyData != nil)

        let json = try JSONSerialization.jsonObject(with: bodyData!) as? [String: Any]

        #expect(json?["reasoning"] == nil)
    }

    // MARK: - Response Type Tests

    @Test
    func responseType() {
        let story = Story()
        _ = GetChapterTitleEndpoint(story: story)

        let _: OpenRouterResponse.Type = GetChapterTitleEndpoint.Response.self

        #expect(true)
    }
}
