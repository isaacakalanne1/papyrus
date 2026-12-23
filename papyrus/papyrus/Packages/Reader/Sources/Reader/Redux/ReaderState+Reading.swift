//
//  ReaderState+Reading.swift
//  Reader
//

import Foundation
import TextGeneration

/// The rules behind the reading screen, kept out of the views so they can be tested.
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

    /// Subscribers get the next chapter written for them as soon as they reach the latest one.
    func shouldWriteNextChapter(of story: Story) -> Bool {
        settingsState.isSubscribed
            && !isLoading
            && story.isOnLatestChapter
            && story.chapterIndex < story.maxNumberOfChapters - 1
    }

    /// Where the reader has scrolled to, if that has moved since the story was last saved.
    var unsavedScrollOffset: CGFloat? {
        guard let story, abs(currentScrollOffset - story.scrollOffset) > 1 else { return nil }
        return currentScrollOffset
    }

    /// Fades the overlay in and out as a menu is dragged open or closed.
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

    /// Moves to the next chapter if it is already written, and writes it if not.
    var nextChapterAction: ReaderAction {
        isOnLatestChapter ? .createChapter(self) : .updateChapterIndex(self, chapterIndex + 1)
    }
}
