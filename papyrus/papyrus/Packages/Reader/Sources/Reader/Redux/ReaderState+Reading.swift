//
//  ReaderState+Reading.swift
//  Reader
//

import Foundation
import TextGeneration

extension ReaderState {
    func chapterFooter(for story: Story) -> ChapterFooter {
        if story.isOnLatestChapter {
            if let failedGenerationAction {
                return .generationFailed(retryAction: failedGenerationAction)
            }
            if isLoading {
                return .writingNextChapter
            }
        }
        return story.chapterIndex == story.maxNumberOfChapters - 1 ? .createSequel : .nextChapter
    }

    func shouldWriteNextChapter(of story: Story) -> Bool {
        settingsState.isSubscribed
            && !isLoading
            && story.isOnLatestChapter
            && story.chapterIndex < story.maxNumberOfChapters - 1
    }

    var unsavedScrollOffset: CGFloat? {
        guard let story, abs(currentScrollOffset - story.scrollOffset) > 1 else { return nil }
        return currentScrollOffset
    }

    var menuOverlayOpacity: Double {
        let dragProgress = dragOffset / 280
        let openAmount = switch menuStatus {
        case .closed: abs(dragProgress)
        case .storyOpen: 1 + dragProgress
        case .settingsOpen: 1 - dragProgress
        }
        return 0.3 * max(0, min(openAmount, 1))
    }
}

extension Story {
    var isOnLatestChapter: Bool {
        chapterIndex == chapters.count - 1
    }

    var nextChapterAction: ReaderAction {
        isOnLatestChapter ? .createChapter(self) : .updateChapterIndex(self, chapterIndex + 1)
    }

    func openingChapter(at index: Int) -> Story {
        var story = self
        story.chapterIndex = max(0, min(index, chapters.count - 1))
        story.scrollOffset = 0
        return story
    }
}
