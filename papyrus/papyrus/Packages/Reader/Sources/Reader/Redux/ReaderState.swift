//
//  ReaderState.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import Foundation
import Settings
import TextGeneration

public enum ReaderField: Equatable, Sendable {
    case mainCharacter
    case settingDetails
}

public enum MenuStatus: Equatable, Sendable {
    case closed
    case storyOpen
    case settingsOpen
}

public enum LoadingStep: Equatable, Sendable {
    case idle
    case preparing
    case identifyingTheme
    case creatingPlotOutline
    case condensingPlotOutline
    case creatingChapterBreakdown
    case parsingChapterSummaries
    case analyzingStructure
    case preparingNarrative
    case writingChapter
}

public struct ReaderState: Equatable, Sendable {
    var mainCharacter: String
    var setting: String
    var loadedStories: [Story]
    /// Stories deleted this session, so that one still being generated isn't added back.
    var deletedStoryIds: Set<UUID> = []
    var story: Story?
    var sequelStory: Story?
    var isLoading: Bool
    var loadingStep: LoadingStep
    var settingsState: SettingsState
    var showStoryForm: Bool
    var showSubscriptionSheet: Bool
    var selectedStoryForDetails: Story?
    var focusedField: ReaderField?

    // Error state: the pipeline action that should be retried on "Try Again"
    var failedGenerationAction: ReaderAction?

    // Deletion confirmation: the story awaiting user confirmation before deletion
    var storyPendingDeletion: Story?

    // Interactive story mode
    var interactiveInputText: String
    var undoneChapters: [Chapter]

    // UI State
    var menuStatus: MenuStatus
    var dragOffset: CGFloat
    var isSequelMode: Bool
    var currentScrollOffset: CGFloat
    var scrollViewHeight: CGFloat

    public init(
        mainCharacter: String = "",
        setting: String = "",
        loadedStories: [Story] = [],
        story: Story? = nil,
        sequelStory: Story? = nil,
        isLoading: Bool = false,
        loadingStep: LoadingStep = .idle,
        settingsState: SettingsState = SettingsState(),
        showStoryForm: Bool = false,
        showSubscriptionSheet: Bool = false,
        selectedStoryForDetails: Story? = nil,
        focusedField: ReaderField? = nil,
        failedGenerationAction: ReaderAction? = nil,
        storyPendingDeletion: Story? = nil,
        interactiveInputText: String = "",
        undoneChapters: [Chapter] = [],
        menuStatus: MenuStatus = .closed,
        dragOffset: CGFloat = 0,
        isSequelMode: Bool = false,
        currentScrollOffset: CGFloat = 0,
        scrollViewHeight: CGFloat = 0
    ) {
        self.mainCharacter = mainCharacter
        self.setting = setting
        self.loadedStories = loadedStories
        self.story = story
        self.sequelStory = sequelStory
        self.isLoading = isLoading
        self.loadingStep = loadingStep
        self.settingsState = settingsState
        self.showStoryForm = showStoryForm
        self.showSubscriptionSheet = showSubscriptionSheet
        self.selectedStoryForDetails = selectedStoryForDetails
        self.focusedField = focusedField
        self.failedGenerationAction = failedGenerationAction
        self.storyPendingDeletion = storyPendingDeletion
        self.interactiveInputText = interactiveInputText
        self.undoneChapters = undoneChapters
        self.menuStatus = menuStatus
        self.dragOffset = dragOffset
        self.isSequelMode = isSequelMode
        self.currentScrollOffset = currentScrollOffset
        self.scrollViewHeight = scrollViewHeight
    }

    func loadedStory(withId id: UUID) -> Story? {
        loadedStories.first { $0.id == id }
    }

    // MARK: - Computed Properties

    var contentState: ContentState {
        if let story = story {
            if story.mode == .interactive {
                return .interactiveStory(story)
            } else if !story.chapters.isEmpty,
                      story.chapterIndex < story.chapters.count
            {
                return .story(story)
            }
        }
        return .welcome
    }

    var canCreateChapter: Bool {
        let isAtFreeLimit = (story?.chapters.count ?? 0) >= 2
        return settingsState.isSubscribed || !isAtFreeLimit
    }

    var canGenerateParagraph: Bool {
        let isAtFreeLimit = (story?.chapters.count ?? 0) >= 20
        return settingsState.isSubscribed || !isAtFreeLimit
    }
}
