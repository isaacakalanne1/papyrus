//
//  StoryGenerationEffects.swift
//  Reader
//

import TextGeneration

struct StoryGenerationEffects {
    let state: ReaderState
    let environment: ReaderEnvironmentProtocol

    private var gate: SubscriptionGate {
        SubscriptionGate(environment: environment.subscriptionEnvironment)
    }

    func requestSequel() async -> ReaderAction {
        await gate.allow(.beginCreateSequel, isWithinFreeLimit: state.canCreateChapter)
    }

    func requestChapter(of story: Story) async -> ReaderAction {
        await gate.allow(.generate(.chapter, story), isWithinFreeLimit: state.canCreateChapter)
    }

    func requestParagraph(of story: Story, after chapterAction: ChapterAction?) async -> ReaderAction {
        var pendingStory = story
        pendingStory.chapters.append(Chapter(action: chapterAction))
        return await gate.allow(.generate(.nextParagraph, pendingStory), isWithinFreeLimit: state.canGenerateParagraph)
    }

    func planSequel() async -> ReaderAction {
        guard let currentStory = state.story,
              let sequelStory = state.sequelStory else { return .failedToCreateChapter(.beginCreateSequel) }
        do {
            try await environment.saveStory(currentStory)
            let plannedSequel = try await environment.createSequelPlotOutline(
                story: sequelStory,
                previousStory: currentStory
            )
            return .onGenerated(.plotOutline, plannedSequel)
        } catch {
            return .failedToCreateChapter(.beginCreateSequel)
        }
    }

    func generate(_ step: StoryCreationStep, for story: Story) async -> ReaderAction {
        if step == .chapter, story.chapterSummaries.isEmpty {
            return .generate(.storyDetails, story)
        }
        do {
            let generatedStory = try await environment.generate(
                step,
                for: story,
                sentenceCount: state.settingsState.sentenceCount
            )
            return .onGenerated(step, generatedStory)
        } catch {
            return .failedToCreateChapter(.generate(step, story))
        }
    }

    func continuePipeline(after step: StoryCreationStep, with story: Story) -> ReaderAction? {
        guard !state.deletedStoryIds.contains(story.id) else { return nil }
        if let nextStep = step.next {
            return .generate(nextStep, story)
        }
        return .saveStory(state.loadedStory(withId: story.id) ?? story)
    }
}
