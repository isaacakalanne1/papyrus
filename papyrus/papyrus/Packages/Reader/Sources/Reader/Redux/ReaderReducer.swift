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
        newState.isLoading = true
        newState.showStoryForm = false
        newState.isSequelMode = false
        newState.loadingStep = StoryCreationStep.first(for: mode).loadingStep
        newState.story = .init(
            mainCharacter: newState.mainCharacter,
            setting: newState.setting,
            perspective: newState.settingsState.perspective,
            mode: mode
        )

    case .beginCreateSequel:
        newState.isLoading = true
        newState.showStoryForm = false
        newState.isSequelMode = true
        newState.loadingStep = .identifyingTheme
        if var sequel = newState.story {
            sequel.prequelIds.append(sequel.id)
            sequel.sequelIds = []
            sequel.id = UUID()
            // An empty title and chapter count make the pipeline create the sequel's own.
            sequel.title = ""
            sequel.maxNumberOfChapters = 0
            sequel.mainCharacter = newState.mainCharacter
            sequel.setting = newState.setting
            sequel.chapters = []
            sequel.chapterIndex = 0
            sequel.scrollOffset = 0
            sequel.perspective = newState.settingsState.perspective
            newState.sequelStory = sequel
        }

    case .submitInteractiveAction:
        newState.isLoading = true
        newState.undoneChapters = []

    // MARK: - Story Creation Pipeline

    case let .generate(step, story):
        newState.isLoading = true
        newState.loadingStep = step.loadingStep
        newState = updateStoryInState(newState, story: story)

    case let .onGenerated(step, story):
        if step == .chapter, var latestStory = newState.loadedStory(withId: story.id) {
            // The story may have changed while its chapter was being written, such as its scroll position.
            latestStory.chapters = story.chapters
            newState = updateStoryInState(newState, story: latestStory)
        } else {
            newState = updateStoryInState(newState, story: story)
        }
        newState.isLoading = step.next(for: story) != nil && !newState.deletedStoryIds.contains(story.id)
        if !newState.isLoading {
            newState.loadingStep = .idle
            newState.failedGenerationAction = nil
        }
        if step == .nextParagraph {
            newState.interactiveInputText = ""
        }

    case let .failedToCreateChapter(retryAction):
        newState.isLoading = false
        newState.loadingStep = .idle
        newState.failedGenerationAction = retryAction

    case .dismissGenerationError:
        newState.failedGenerationAction = nil

    case .retryGeneration:
        newState.failedGenerationAction = nil
        newState.isLoading = true
        newState.loadingStep = .preparing

    // MARK: - Interactive Stories

    case .undoInteractiveChapter:
        guard let last = newState.story?.chapters.last,
              (newState.story?.chapters.count ?? 0) > 1 else { break }
        newState.story?.chapters.removeLast()
        newState.undoneChapters.append(last)
        if case let .next(text) = last.action {
            newState.interactiveInputText = text
        } else {
            newState.interactiveInputText = ""
        }

    case .redoInteractiveChapter:
        guard let chapter = newState.undoneChapters.popLast() else { break }
        newState.story?.chapters.append(chapter)
        if let next = newState.undoneChapters.last,
           case let .next(text) = next.action
        {
            newState.interactiveInputText = text
        } else {
            newState.interactiveInputText = ""
        }

    case let .setInteractiveMode(mode):
        newState.settingsState.storyMode = mode

    case let .setInteractiveInputText(text):
        newState.interactiveInputText = text

    // MARK: - Story Management

    case let .updateMainCharacter(mainCharacter):
        newState.mainCharacter = mainCharacter

    case let .updateSetting(setting):
        newState.setting = setting

    case let .updatePerspective(p):
        newState.settingsState.perspective = p

    case let .setSentenceCount(count):
        newState.settingsState.sentenceCount = count

    case let .updateStoryTitle(story, title):
        if newState.story?.id == story.id {
            newState.story?.title = title
        }
        if let index = newState.loadedStories.firstIndex(where: { $0.id == story.id }) {
            newState.loadedStories[index].title = title
        }
        if newState.selectedStoryForDetails?.id == story.id {
            newState.selectedStoryForDetails?.title = title
        }

    case .loadAllStories:
        newState.isLoading = true

    case let .onLoadedStories(stories):
        newState.loadedStories = stories
        newState.isLoading = false
        newState.loadingStep = .idle

    case .failedToLoadStories:
        newState.isLoading = false
        newState.loadingStep = .idle

    case let .setStory(story):
        newState.story = story
        newState.currentScrollOffset = story?.scrollOffset ?? 0
        newState.undoneChapters = []

    case let .confirmDeleteStory(story):
        newState.storyPendingDeletion = story

    case .cancelDeleteStory:
        newState.storyPendingDeletion = nil

    case let .onDeletedStory(deletedStoryId):
        newState.deletedStoryIds.insert(deletedStoryId)
        newState.loadedStories.removeAll { $0.id == deletedStoryId }
        if newState.story?.id == deletedStoryId {
            newState.story = nil
        }
        newState.storyPendingDeletion = nil

    case let .updateChapterIndex(story, index):
        var updatedStory = story
        updatedStory.scrollOffset = 0
        updatedStory.chapterIndex = max(0, min(index, story.chapters.count - 1))
        newState.currentScrollOffset = 0
        newState = updateStoryInState(newState, story: updatedStory)

    case let .updateScrollOffset(offset):
        if var story = newState.story {
            story.scrollOffset = offset
            newState = updateStoryInState(newState, story: story)
        }

    case let .refreshSettings(settings):
        newState.settingsState = settings

    case let .setShowStoryForm(show):
        newState.showStoryForm = show

    case let .setShowSubscriptionSheet(show):
        newState.showSubscriptionSheet = show
        newState.isLoading = false
        newState.loadingStep = .idle

    case let .setSelectedStoryForDetails(story):
        newState.selectedStoryForDetails = story

    case let .setFocusedField(field):
        newState.focusedField = field

    case let .reuseStoryDetails(story):
        newState.mainCharacter = story.mainCharacter
        newState.setting = story.setting
        newState.settingsState.perspective = story.perspective
        newState.settingsState.storyMode = story.mode
        newState.selectedStoryForDetails = nil
        newState.showStoryForm = true

    case let .setMenuStatus(status):
        newState.menuStatus = status

    case let .setDragOffset(offset):
        newState.dragOffset = offset

    case let .setIsSequelMode(isSequelMode):
        newState.isSequelMode = isSequelMode

    case let .setCurrentScrollOffset(offset):
        newState.currentScrollOffset = offset

    case let .setScrollViewHeight(height):
        newState.scrollViewHeight = height

    case .saveStory,
         .deleteStory,
         .createSequel,
         .createChapter,
         .failedToDeleteStory,
         .loadSubscriptions:
        break
    }

    return newState
}

// MARK: - Helpers

private func updateStoryInState(_ state: ReaderState, story: Story) -> ReaderState {
    guard !state.deletedStoryIds.contains(story.id) else { return state }
    var newState = state
    if newState.story?.id == story.id {
        newState.story = story
    } else if newState.sequelStory?.id == story.id {
        newState.sequelStory = story
    }
    if let existingIndex = newState.loadedStories.firstIndex(where: { $0.id == story.id }) {
        newState.loadedStories[existingIndex] = story
    } else {
        newState.loadedStories.append(story)
    }
    return newState
}
