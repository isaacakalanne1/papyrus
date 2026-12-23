//
//  ReaderPipelineStepTests.swift
//  Reader
//
//  Created by Isaac Akalanne on 23/12/2026.
//

import Foundation
@testable import Reader
@testable import ReaderMocks
import Testing

@MainActor
class ReaderPipelineStepTests {
    @Test
    func runPipelineStep_success_returnsOnSuccessActionAppliedToTransformedStory() async {
        let inputStory = Story(title: "Input Story")
        let transformedStory = Story(plotOutline: "Transformed plot", title: "Transformed Story")
        var receivedStory: Story?

        let result = await runPipelineStep(
            story: inputStory,
            retryAction: .beginCreateStory,
            transform: { story in
                receivedStory = story
                return transformedStory
            },
            onSuccess: ReaderAction.onCreatedThemeDescription
        )

        #expect(receivedStory?.id == inputStory.id)
        #expect(result == .onCreatedThemeDescription(transformedStory))
    }

    @Test
    func runPipelineStep_failure_returnsFailedToCreateChapterWithExactRetryAction() async {
        let inputStory = Story(title: "Input Story")
        let retryAction = ReaderAction.createPlotOutline(inputStory)

        let result = await runPipelineStep(
            story: inputStory,
            retryAction: retryAction,
            transform: { _ in throw ReaderTestError("Transform failed") },
            onSuccess: ReaderAction.onCreatedPlotOutline
        )

        #expect(result == .failedToCreateChapter(retryAction))
    }

    @Test
    func runPipelineStep_failure_doesNotReturnOnSuccessAction() async {
        let inputStory = Story(title: "Input Story")

        let result = await runPipelineStep(
            story: inputStory,
            retryAction: .getStoryDetails(inputStory),
            transform: { _ in throw ReaderTestError("Transform failed") },
            onSuccess: ReaderAction.onGetStoryDetails
        )

        #expect(result != .onGetStoryDetails(inputStory))
        #expect(result == .failedToCreateChapter(.getStoryDetails(inputStory)))
    }
}
