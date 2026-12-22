//
//  ReaderAction.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import Foundation
import Settings
import TextGeneration

public indirect enum ReaderAction: Equatable, Sendable {
    // MARK: - Story Creation

    case createStory(StoryMode)
    case createSequel
    case beginCreateSequel
    case createChapter(Story)
    case submitInteractiveAction(Story, ChapterAction?)

    // MARK: - Story Creation Pipeline (see StoryCreationStep)

    case generate(StoryCreationStep, Story)
    case onGenerated(StoryCreationStep, Story)
    case failedToCreateChapter(ReaderAction)
    case dismissGenerationError
    case retryGeneration(ReaderAction)

    // MARK: - Interactive Stories

    case setInteractiveMode(StoryMode)
    case setInteractiveInputText(String)
    case undoInteractiveChapter
    case redoInteractiveChapter

    // MARK: - Story Management

    case loadAllStories
    case onLoadedStories([Story])
    case failedToLoadStories
    case setStory(Story?)
    case confirmDeleteStory(Story)
    case cancelDeleteStory
    case deleteStory(UUID)
    case onDeletedStory(UUID)
    case failedToDeleteStory(UUID)

    // MARK: - Story Properties

    case updateMainCharacter(String)
    case updateSetting(String)
    case updatePerspective(StoryPerspective)
    case setSentenceCount(Int)
    case updateStoryTitle(Story, String)
    case updateChapterIndex(Story, Int)
    case updateScrollOffset(CGFloat)
    case saveStory(Story)
    case refreshSettings(SettingsState)
    case setShowStoryForm(Bool)
    case setShowSubscriptionSheet(Bool)
    case loadSubscriptions
    case setSelectedStoryForDetails(Story?)
    case setFocusedField(ReaderField?)
    case reuseStoryDetails(Story)

    // MARK: - UI State Actions

    case setMenuStatus(MenuStatus)
    case setDragOffset(CGFloat)
    case setIsSequelMode(Bool)
    case setCurrentScrollOffset(CGFloat)
    case setScrollViewHeight(CGFloat)
}
