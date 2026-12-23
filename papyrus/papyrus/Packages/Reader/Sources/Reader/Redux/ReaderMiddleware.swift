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
    // MARK: - Entry Points (subscription gate lives here)

    case .createStory:
        return .beginCreateStory

    case .createInteractiveStory:
        return .beginCreateInteractiveStory

    case .createSequel:
        if !state.canCreateChapter {
            let isSubscribed = await (try? environment.subscriptionEnvironment.checkSubscriptionStatus()) ?? false
            if !isSubscribed { return .setShowSubscriptionSheet(true) }
        }
        return .beginCreateSequel

    case let .createChapter(story):
        if !state.canCreateChapter {
            let isSubscribed = await (try? environment.subscriptionEnvironment.checkSubscriptionStatus()) ?? false
            if !isSubscribed { return .setShowSubscriptionSheet(true) }
        }
        return .beginCreateChapter(story)

    // MARK: - Story Creation Pipeline

    case .beginCreateStory:
        guard let story = state.story else { return .failedToCreateChapter(.beginCreateStory) }
        return .createStoryTheme(story)

    case .beginCreateInteractiveStory:
        guard let story = state.story else { return .failedToCreateChapter(.beginCreateInteractiveStory) }
        return .generateFirstParagraph(story)

    case let .generateFirstParagraph(story):
        return await runPipelineStep(
            story: story,
            retryAction: .generateFirstParagraph(story),
            transform: { try await environment.generateParagraph(story: $0, sentenceCount: state.settingsState.sentenceCount) },
            onSuccess: ReaderAction.onGeneratedFirstParagraph
        )

    case let .onGeneratedFirstParagraph(story):
        return .getChapterTitle(story)

    case let .submitInteractiveAction(story, action):
        if !state.canGenerateParagraph {
            let isSubscribed = await (try? environment.subscriptionEnvironment.checkSubscriptionStatus()) ?? false
            if !isSubscribed { return .setShowSubscriptionSheet(true) }
        }

        var pendingStory = story
        pendingStory.chapters.append(.init(content: "", action: action ?? nil))
        return .beginGenerateParagraph(pendingStory)

    case let .beginGenerateParagraph(story):
        return await runPipelineStep(
            story: story,
            retryAction: .beginGenerateParagraph(story),
            transform: { try await environment.generateParagraph(story: $0, sentenceCount: state.settingsState.sentenceCount) },
            onSuccess: ReaderAction.onGeneratedParagraph
        )

    case let .onGeneratedParagraph(story):
        return .saveStory(story)

    case .beginCreateSequel:
        guard let currentStory = state.story,
              let sequelStory = state.sequelStory else { return .failedToCreateChapter(.beginCreateSequel) }
        return await runPipelineStep(
            story: sequelStory,
            retryAction: .beginCreateSequel,
            transform: {
                try await environment.saveStory(currentStory)
                return try await environment.createSequelPlotOutline(story: $0, previousStory: currentStory)
            },
            onSuccess: ReaderAction.onCreatedPlotOutline
        )

    case let .createStoryTheme(story):
        return await runPipelineStep(
            story: story,
            retryAction: .createStoryTheme(story),
            transform: environment.createStoryTheme,
            onSuccess: ReaderAction.onCreatedThemeDescription
        )

    case let .onCreatedThemeDescription(story):
        return .createPlotOutline(story)

    case let .createPlotOutline(story):
        return await runPipelineStep(
            story: story,
            retryAction: .createPlotOutline(story),
            transform: environment.createPlotOutline,
            onSuccess: ReaderAction.onCreatedPlotOutline
        )

    case let .onCreatedPlotOutline(story):
        return .condensePlotOutline(story)

    case let .condensePlotOutline(story):
        return await runPipelineStep(
            story: story,
            retryAction: .condensePlotOutline(story),
            transform: environment.condensePlotOutline,
            onSuccess: ReaderAction.onCondensedPlotOutline
        )

    case let .onCondensedPlotOutline(story):
        return .createChapterBreakdown(story)

    case let .createChapterBreakdown(story):
        return await runPipelineStep(
            story: story,
            retryAction: .createChapterBreakdown(story),
            transform: environment.createChapterBreakdown,
            onSuccess: ReaderAction.onCreatedChapterBreakdown
        )

    case let .onCreatedChapterBreakdown(story):
        return .parseChapterSummaries(story)

    case let .parseChapterSummaries(story):
        return await runPipelineStep(
            story: story,
            retryAction: .parseChapterSummaries(story),
            transform: environment.parseChapterSummaries,
            onSuccess: ReaderAction.onParsedChapterSummaries
        )

    case let .onParsedChapterSummaries(story):
        if story.maxNumberOfChapters > 0 {
            return .beginCreateChapter(story)
        } else {
            return .getStoryDetails(story)
        }

    case let .getStoryDetails(story):
        return await runPipelineStep(
            story: story,
            retryAction: .getStoryDetails(story),
            transform: environment.getStoryDetails,
            onSuccess: ReaderAction.onGetStoryDetails
        )

    case let .onGetStoryDetails(story):
        return .getChapterTitle(story)

    case let .getChapterTitle(story):
        return await runPipelineStep(
            story: story,
            retryAction: .getChapterTitle(story),
            transform: environment.getChapterTitle,
            onSuccess: ReaderAction.onGetChapterTitle
        )

    case let .onGetChapterTitle(story):
        return story.mode == .interactive ? .saveStory(story) : .beginCreateChapter(story)

    case let .beginCreateChapter(story):
        if story.chapterSummaries.isEmpty {
            return .parseChapterSummaries(story)
        }
        return await runPipelineStep(
            story: story,
            retryAction: .beginCreateChapter(story),
            transform: environment.createChapter,
            onSuccess: ReaderAction.onCreatedChapter
        )

    case let .onCreatedChapter(story):
        guard state.story?.id == story.id, let storyToSave = state.story else { return nil }
        return .saveStory(storyToSave)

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
        do {
            try await environment.saveStory(story)
            for prequelId in story.prequelIds {
                if var prequelStory = try await environment.loadStory(withId: prequelId) {
                    if !prequelStory.sequelIds.contains(story.id) {
                        prequelStory.sequelIds.append(story.id)
                        try await environment.saveStory(prequelStory)
                    }
                }
            }
            return nil
        } catch {
            return nil
        }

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

    case let .retryGeneration(retryAction):
        return retryAction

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
         .redoInteractiveChapter,
         .onParsedChapterSummaries:
        return nil
    }
}
