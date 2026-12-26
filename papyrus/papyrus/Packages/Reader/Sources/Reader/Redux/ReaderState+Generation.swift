//
//  ReaderState+Generation.swift
//  Reader
//

import Settings
import TextGeneration

extension ReaderState {
    mutating func startLoading(_ step: LoadingStep) {
        isLoading = true
        loadingStep = step
    }

    mutating func stopLoading() {
        isLoading = false
        loadingStep = .idle
    }

    mutating func stopLoadingUnlessGenerating() {
        if loadingStep == .idle {
            isLoading = false
        }
    }

    mutating func startStory(mode: StoryMode) {
        startLoading(StoryCreationStep.first(for: mode).loadingStep)
        showStoryForm = false
        isSequelMode = false
        story = Story(
            mainCharacter: mainCharacter,
            setting: setting,
            perspective: settingsState.perspective,
            mode: mode
        )
    }

    mutating func startSequel() {
        startLoading(.creatingPlotOutline)
        showStoryForm = false
        isSequelMode = true
        guard let story else { return }
        sequelStory = story.makeSequel(
            mainCharacter: mainCharacter,
            setting: setting,
            perspective: settingsState.perspective
        )
    }

    mutating func finish(_ step: StoryCreationStep, with generatedStory: Story) {
        updateStory(step == .chapter ? addingNewChapters(from: generatedStory) : generatedStory)

        if step.next == nil || deletedStoryIds.contains(generatedStory.id) {
            stopLoading()
            failedGenerationAction = nil
        } else {
            isLoading = true
        }

        if step == .nextParagraph {
            interactiveInputText = ""
        }
    }

    private func addingNewChapters(from generatedStory: Story) -> Story {
        guard var latestStory = loadedStory(withId: generatedStory.id) else { return generatedStory }
        latestStory.chapters = generatedStory.chapters
        return latestStory
    }
}
