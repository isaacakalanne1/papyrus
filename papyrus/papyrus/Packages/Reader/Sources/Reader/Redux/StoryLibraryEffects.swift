//
//  StoryLibraryEffects.swift
//  Reader
//

import Foundation
import TextGeneration

struct StoryLibraryEffects {
    let environment: ReaderEnvironmentProtocol

    func loadAll() async -> ReaderAction {
        do {
            return try await .onLoadedStories(environment.loadAllStories())
        } catch {
            return .failedToLoadStories
        }
    }

    func delete(withId id: UUID) async -> ReaderAction {
        do {
            try await environment.deleteStory(withId: id)
            return .onDeletedStory(id)
        } catch {
            return .failedToLoadStories
        }
    }

    func rename(_ story: Story, to title: String) -> ReaderAction {
        var renamedStory = story
        renamedStory.title = title
        return .saveStory(renamedStory)
    }
}
