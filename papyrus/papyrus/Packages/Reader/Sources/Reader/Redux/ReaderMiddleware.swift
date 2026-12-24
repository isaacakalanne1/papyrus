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
    let generation = StoryGenerationEffects(state: state, environment: environment)
    let library = StoryLibraryEffects(environment: environment)

    switch action {
    // MARK: - Story Creation

    case let .createStory(mode):
        return state.story.map { .generate(.first(for: mode), $0) }

    case .createSequel:
        return await generation.requestSequel()

    case .beginCreateSequel:
        return await generation.planSequel()

    case let .createChapter(story):
        return await generation.requestChapter(of: story)

    case let .submitInteractiveAction(story, chapterAction):
        return await generation.requestParagraph(of: story, after: chapterAction)

    // MARK: - Story Creation Pipeline

    case let .generate(step, story):
        return await generation.generate(step, for: story)

    case let .onGenerated(step, story):
        return generation.continuePipeline(after: step, with: story)

    case let .retryGeneration(retryAction):
        return retryAction

    // MARK: - Story Management

    case .loadAllStories:
        return await library.loadAll()

    case let .deleteStory(id):
        return await library.delete(withId: id)

    case let .updateStoryTitle(story, title):
        return library.rename(story, to: title)

    case let .updateChapterIndex(story, index):
        return .saveStory(story.openingChapter(at: index))

    case let .saveStory(story):
        try? await environment.saveStoryWithRelationships(story)
        return nil

    case .updateScrollOffset:
        guard let story = state.story else { return nil }
        try? await environment.saveStory(story)
        return nil

    case .loadSubscriptions:
        await environment.loadSubscriptions()
        return nil

    case .updatePerspective,
         .setSentenceCount,
         .setInteractiveMode:
        try? await environment.settingsEnvironment.saveSettings(state.settingsState)
        return nil

    case .failedToCreateChapter,
         .dismissGenerationError,
         .failedToLoadStories,
         .updateSetting,
         .updateMainCharacter,
         .onLoadedStories,
         .setStory,
         .confirmDeleteStory,
         .cancelDeleteStory,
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
         .setInteractiveInputText,
         .undoInteractiveChapter,
         .redoInteractiveChapter:
        return nil
    }
}
