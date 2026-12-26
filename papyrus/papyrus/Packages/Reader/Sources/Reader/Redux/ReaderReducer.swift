//
//  ReaderReducer.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import Foundation
import ReduxKit
import TextGeneration

@MainActor
let readerReducer: Reducer<ReaderState, ReaderAction> = { state, action in
    var newState = state
    switch action {
    // MARK: - Story Creation

    case let .createStory(mode):
        newState.startStory(mode: mode)

    case .beginCreateSequel:
        newState.startSequel()

    case .createChapter:
        newState.isLoading = true

    case .submitInteractiveAction:
        newState.isLoading = true
        newState.undoneChapters = []

    // MARK: - Story Creation Pipeline

    case let .generate(step, story):
        newState.startLoading(step.loadingStep)
        newState.updateStory(story)

    case let .onGenerated(step, story):
        newState.finish(step, with: story)

    case let .failedToCreateChapter(retryAction):
        newState.stopLoading()
        newState.failedGenerationAction = retryAction

    case .dismissGenerationError:
        newState.failedGenerationAction = nil

    case .retryGeneration:
        newState.startLoading(.preparing)
        newState.failedGenerationAction = nil

    // MARK: - Interactive Stories

    case .undoInteractiveChapter:
        newState.undoChapter()

    case .redoInteractiveChapter:
        newState.redoChapter()

    case let .setInteractiveMode(mode):
        newState.settingsState.storyMode = mode

    case let .setInteractiveInputText(text):
        newState.interactiveInputText = text

    // MARK: - Story Management

    case .loadAllStories:
        newState.isLoading = true

    case let .onLoadedStories(stories):
        newState.stopLoading()
        newState.loadedStories = stories

    case .failedToLoadStories:
        newState.stopLoading()

    case let .setStory(story):
        newState.openStory(story)

    case let .confirmDeleteStory(story):
        newState.storyPendingDeletion = story

    case .cancelDeleteStory:
        newState.storyPendingDeletion = nil

    case let .onDeletedStory(id):
        newState.removeStory(withId: id)

    case let .updateStoryTitle(story, title):
        newState.renameStory(withId: story.id, to: title)

    case let .updateChapterIndex(story, index):
        newState.currentScrollOffset = 0
        newState.updateStory(story.openingChapter(at: index))

    case let .updateScrollOffset(offset):
        if var story = newState.story {
            story.scrollOffset = offset
            newState.updateStory(story)
        }

    case let .updateMainCharacter(mainCharacter):
        newState.mainCharacter = mainCharacter

    case let .updateSetting(setting):
        newState.setting = setting

    case let .updatePerspective(perspective):
        newState.settingsState.perspective = perspective

    case let .reuseStoryDetails(story):
        newState.reuseDetails(of: story)

    case let .setShowStoryForm(show):
        newState.showStoryForm = show

    case let .setIsSequelMode(isSequelMode):
        newState.isSequelMode = isSequelMode

    case let .setFocusedField(field):
        newState.focusedField = field

    case let .setSentenceCount(count):
        newState.settingsState.sentenceCount = count

    case let .refreshSettings(settings):
        newState.settingsState = settings

    case let .setShowSubscriptionSheet(show):
        newState.stopLoadingUnlessGenerating()
        newState.showSubscriptionSheet = show

    case let .setSelectedStoryForDetails(story):
        newState.selectedStoryForDetails = story

    case let .setMenuStatus(status):
        newState.menuStatus = status

    case let .setDragOffset(offset):
        newState.dragOffset = offset

    case let .setCurrentScrollOffset(offset):
        newState.currentScrollOffset = offset

    case .saveStory,
         .deleteStory,
         .createSequel,
         .failedToDeleteStory,
         .loadSubscriptions:
        break
    }

    return newState
}
