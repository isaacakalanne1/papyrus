//
//  ReaderMiddleware.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import Foundation
import ReduxKit

@MainActor
let readerMiddleware: Middleware<ReaderState, ReaderAction, ReaderEnvironmentProtocol> = { state, action, environment in
    switch action {
    // MARK: - Story Creation

    case let .createStory(mode):
        return state.story.map { .generate(.first(for: mode), $0) }

    case .createSequel:
        guard await isAllowed(state.canCreateChapter, environment) else { return .setShowSubscriptionSheet(true) }
        return .beginCreateSequel

    case .beginCreateSequel:
        guard let currentStory = state.story,
              let sequelStory = state.sequelStory else { return .failedToCreateChapter(action) }
        do {
            try await environment.saveStory(currentStory)
            let sequelWithPlot = try await environment.createSequelPlotOutline(
                story: sequelStory,
                previousStory: currentStory
            )
            return .onGenerated(.plotOutline, sequelWithPlot)
        } catch {
            return .failedToCreateChapter(action)
        }

    case let .createChapter(story):
        guard await isAllowed(state.canCreateChapter, environment) else { return .setShowSubscriptionSheet(true) }
        return .generate(.chapter, story)

    case let .submitInteractiveAction(story, chapterAction):
        guard await isAllowed(state.canGenerateParagraph, environment) else { return .setShowSubscriptionSheet(true) }
        var pendingStory = story
        pendingStory.chapters.append(.init(action: chapterAction))
        return .generate(.nextParagraph, pendingStory)

    // MARK: - Story Creation Pipeline

    case let .generate(.chapter, story) where story.chapterSummaries.isEmpty:
        // Stories saved before chapter summaries existed need them before a chapter can be written.
        return .generate(.chapterSummaries, story)

    case let .generate(step, story):
        do {
            let generatedStory = try await environment.generate(
                step,
                for: story,
                sentenceCount: state.settingsState.sentenceCount
            )
            return .onGenerated(step, generatedStory)
        } catch {
            return .failedToCreateChapter(action)
        }

    case let .onGenerated(step, story):
        // Don't bring back a story that was deleted while it was being generated.
        guard !state.deletedStoryIds.contains(story.id) else { return nil }
        if let nextStep = step.next(for: story) {
            return .generate(nextStep, story)
        }
        // Save the reducer's copy, which keeps changes made while the story was being generated.
        return .saveStory(state.loadedStory(withId: story.id) ?? story)

    case let .retryGeneration(retryAction):
        return retryAction

    // MARK: - Story Management

    case .loadAllStories:
        do {
            let stories = try await environment.loadAllStories()
            return .onLoadedStories(stories)
        } catch {
            return .failedToLoadStories
        }

    case let .deleteStory(id):
        do {
            try await environment.deleteStory(withId: id)
            return .onDeletedStory(id)
        } catch {
            return .failedToLoadStories
        }

    case let .updateChapterIndex(story, index):
        var updatedStory = story
        updatedStory.chapterIndex = max(0, min(index, story.chapters.count - 1))
        updatedStory.scrollOffset = 0
        return .saveStory(updatedStory)

    case let .saveStory(story):
        try? await environment.saveStoryWithRelationships(story)
        return nil

    case let .updateScrollOffset(offset):
        if var story = state.story {
            story.scrollOffset = offset
            do {
                try await environment.saveStory(story)
                return nil
            } catch {
                return nil
            }
        }
        return nil

    case .confirmDeleteStory:
        return nil

    case .cancelDeleteStory:
        return nil

    case .loadSubscriptions:
        await environment.loadSubscriptions()
        return nil

    case let .updatePerspective(p):
        var updatedSettings = state.settingsState
        updatedSettings.perspective = p
        try? await environment.settingsEnvironment.saveSettings(updatedSettings)
        return nil

    case let .setSentenceCount(count):
        var updatedSettings = state.settingsState
        updatedSettings.sentenceCount = count
        try? await environment.settingsEnvironment.saveSettings(updatedSettings)
        return nil

    case let .updateStoryTitle(story, title):
        var updatedStory = story
        updatedStory.title = title
        return .saveStory(updatedStory)

    case let .setInteractiveMode(mode):
        var updatedSettings = state.settingsState
        updatedSettings.storyMode = mode
        try? await environment.settingsEnvironment.saveSettings(updatedSettings)
        return nil

    case .failedToCreateChapter(_),
         .dismissGenerationError,
         .failedToLoadStories,
         .updateSetting,
         .updateMainCharacter,
         .onLoadedStories,
         .setStory,
         .onDeletedStory,
         .failedToDeleteStory,
         .refreshSettings,
         .setShowStoryForm,
         .setShowSubscriptionSheet,
         .setSelectedStoryForDetails,
         .setFocusedField,
         .setMenuStatus,
         .setDragOffset,
         .setIsSequelMode,
         .setCurrentScrollOffset,
         .reuseStoryDetails,
         .setScrollViewHeight,
         .setInteractiveInputText,
         .undoInteractiveChapter,
         .redoInteractiveChapter:
        return nil
    }
}

/// Subscribers can always generate; everyone else only within the free limit.
private func isAllowed(_ isWithinFreeLimit: Bool, _ environment: ReaderEnvironmentProtocol) async -> Bool {
    if isWithinFreeLimit { return true }
    return await (try? environment.subscriptionEnvironment.checkSubscriptionStatus()) ?? false
}
