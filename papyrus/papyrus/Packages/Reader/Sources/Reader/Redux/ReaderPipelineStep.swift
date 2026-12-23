//
//  ReaderPipelineStep.swift
//  Reader
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import Foundation

@MainActor
func runPipelineStep(
    story: Story,
    retryAction: ReaderAction,
    transform: (Story) async throws -> Story,
    onSuccess: (Story) -> ReaderAction
) async -> ReaderAction {
    do {
        let transformedStory = try await transform(story)
        return onSuccess(transformedStory)
    } catch {
        return .failedToCreateChapter(retryAction)
    }
}
