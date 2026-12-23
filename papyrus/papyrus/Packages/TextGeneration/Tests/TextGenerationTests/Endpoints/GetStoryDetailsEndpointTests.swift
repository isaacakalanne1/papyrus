//
//  GetStoryDetailsEndpointTests.swift
//  TextGeneration
//
//  Created by Isaac Akalanne on 04/10/2025.
//

import Foundation
import SDNetworkCore
import Testing
@testable import TextGeneration

class GetStoryDetailsEndpointTests {
    // MARK: - Initialization Tests

    @Test
    func initialization() {
        let story = Story(chaptersBreakdown: "Chapter 1: The Beginning\nChapter 2: The Middle")
        let endpoint = GetStoryDetailsEndpoint(story: story)

        #expect(endpoint.story.chaptersBreakdown == "Chapter 1: The Beginning\nChapter 2: The Middle")
    }

    // MARK: - Path Tests

    @Test
    func path() {
        let story = Story()
        let endpoint = GetStoryDetailsEndpoint(story: story)

        #expect(endpoint.path == "/api/v1/chat/completions")
    }

    // MARK: - Body Tests

    @Test
    func body_createsValidData() {
        let story = Story(chaptersBreakdown: "Chapter 1: Introduction\nChapter 2: Development")
        let endpoint = GetStoryDetailsEndpoint(story: story)

        let bodyData = endpoint.body

        #expect(bodyData != nil)
        #expect(bodyData!.count > 0)
    }

    @Test
    func body_containsCorrectJSON() throws {
        let chaptersBreakdown = "Chapter 1: The Quest Begins\nChapter 2: Meeting Allies\nChapter 3: First Challenge"
        let story = Story(chaptersBreakdown: chaptersBreakdown)
        let endpoint = GetStoryDetailsEndpoint(story: story)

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
        #expect(systemContent?.contains("only valid JSON") == true)

        let userMessage = messages?[1]
        #expect(userMessage?["role"] as? String == "user")
        let userContent = userMessage?["content"] as? String
        #expect(userContent?.contains(chaptersBreakdown) == true)
        #expect(userContent?.contains("\"title\"") == true)
        #expect(userContent?.contains("\"chapters\"") == true)
        #expect(userContent?.contains("\"chapterNumber\"") == true)
        #expect(userContent?.contains("\"summary\"") == true)
    }

    @Test
    func body_includesChaptersBreakdownInUserMessage() throws {
        let chaptersBreakdown = "Chapter 1: Opening Scene\nChapter 2: Character Development\nChapter 3: Plot Twist\nChapter 4: Climax\nChapter 5: Resolution"
        let story = Story(chaptersBreakdown: chaptersBreakdown)
        let endpoint = GetStoryDetailsEndpoint(story: story)

        let bodyData = endpoint.body
        #expect(bodyData != nil)

        let json = try JSONSerialization.jsonObject(with: bodyData!) as? [String: Any]
        let messages = json?["messages"] as? [[String: Any]]
        let userMessage = messages?[1]
        let userContent = userMessage?["content"] as? String

        #expect(userContent?.contains(chaptersBreakdown) == true)
    }

    // MARK: - Response Type Tests

    @Test
    func responseType() {
        let story = Story()
        _ = GetStoryDetailsEndpoint(story: story)

        let _: OpenRouterResponse.Type = GetStoryDetailsEndpoint.Response.self

        #expect(true)
    }
}
