//
//  ReaderState+Library.swift
//  Reader
//

import Foundation
import TextGeneration

extension ReaderState {
    mutating func openStory(_ newStory: Story?) {
        story = newStory
        currentScrollOffset = newStory?.scrollOffset ?? 0
        undoneChapters = []
    }

    mutating func updateStory(_ updatedStory: Story) {
        guard !deletedStoryIds.contains(updatedStory.id) else { return }

        if story?.id == updatedStory.id {
            story = updatedStory
        } else if sequelStory?.id == updatedStory.id {
            sequelStory = updatedStory
        }

        if let index = loadedStories.firstIndex(where: { $0.id == updatedStory.id }) {
            loadedStories[index] = updatedStory
        } else {
            loadedStories.append(updatedStory)
        }
    }

    mutating func renameStory(withId id: UUID, to title: String) {
        if story?.id == id {
            story?.title = title
        }
        if let index = loadedStories.firstIndex(where: { $0.id == id }) {
            loadedStories[index].title = title
        }
        if selectedStoryForDetails?.id == id {
            selectedStoryForDetails?.title = title
        }
    }

    mutating func removeStory(withId id: UUID) {
        deletedStoryIds.insert(id)
        loadedStories.removeAll { $0.id == id }
        if story?.id == id {
            story = nil
        }
        storyPendingDeletion = nil
    }

    mutating func reuseDetails(of story: Story) {
        mainCharacter = story.mainCharacter
        setting = story.setting
        settingsState.perspective = story.perspective
        settingsState.storyMode = story.mode
        selectedStoryForDetails = nil
        showStoryForm = true
    }
}
