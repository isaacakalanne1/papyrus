//
//  ReaderStateReadingTests.swift
//  ReaderTests
//

import PapyrusStyleKit
@testable import Reader
import ReaderMocks
import Settings
import SwiftUI
import Testing
import TextGeneration
import TextGenerationMocks

struct ReaderStateReadingTests {
    private func story(chapterIndex: Int, written: Int = 2) -> Story {
        .arrange(
            chapterIndex: chapterIndex,
            maxNumberOfChapters: 5,
            chapters: (0 ..< written).map { Chapter(content: "Chapter \($0 + 1)") }
        )
    }

    // MARK: - Chapter footer

    @Test(arguments: [0, 1])
    func chapterFooter_moreChaptersPlanned_offersNextChapter(chapterIndex: Int) {
        #expect(ReaderState.arrange.chapterFooter(for: story(chapterIndex: chapterIndex)) == .nextChapter)
    }

    @Test
    func chapterFooter_finalChapter_offersSequel() {
        #expect(ReaderState.arrange.chapterFooter(for: story(chapterIndex: 4, written: 5)) == .createSequel)
    }

    @Test
    func chapterFooter_loading_showsProgressOnLatestChapterOnly() {
        let state = ReaderState.arrange(isLoading: true)

        #expect(state.chapterFooter(for: story(chapterIndex: 1)) == .writingNextChapter)
        #expect(state.chapterFooter(for: story(chapterIndex: 0)) == .nextChapter)
    }

    @Test
    func chapterFooter_failure_offersRetryOnLatestChapterOnly() {
        let state = ReaderState.arrange(isLoading: true, failedGenerationAction: .createSequel)

        #expect(state.chapterFooter(for: story(chapterIndex: 1)) == .generationFailed(retryAction: .createSequel))
        #expect(state.chapterFooter(for: story(chapterIndex: 0)) == .nextChapter)
    }

    // MARK: - Next chapter

    @Test
    func nextChapterAction_nextChapterAlreadyWritten_opensIt() {
        let story = story(chapterIndex: 0)

        #expect(story.nextChapterAction == .updateChapterIndex(story, 1))
    }

    @Test
    func nextChapterAction_onLatestChapter_writesNextOne() {
        let story = story(chapterIndex: 1)

        #expect(story.nextChapterAction == .createChapter(story))
    }

    @Test(arguments: [
        (isSubscribed: true, isLoading: false, chapterIndex: 1, written: 2, expected: true),
        (isSubscribed: false, isLoading: false, chapterIndex: 1, written: 2, expected: false),
        (isSubscribed: true, isLoading: true, chapterIndex: 1, written: 2, expected: false),
        (isSubscribed: true, isLoading: false, chapterIndex: 0, written: 2, expected: false),
        (isSubscribed: true, isLoading: false, chapterIndex: 4, written: 5, expected: false),
    ])
    func shouldWriteNextChapter(
        isSubscribed: Bool, isLoading: Bool, chapterIndex: Int, written: Int, expected: Bool
    ) {
        let state = ReaderState.arrange(isLoading: isLoading, settingsState: SettingsState(isSubscribed: isSubscribed))

        #expect(state.shouldWriteNextChapter(of: story(chapterIndex: chapterIndex, written: written)) == expected)
    }

    @Test(arguments: [(-1, 0), (0, 0), (1, 1), (2, 1)])
    func openingChapter_staysWithinWrittenChaptersAndStartsAtTheTop(index: Int, expectedIndex: Int) {
        var story = story(chapterIndex: 0)
        story.scrollOffset = 80
        var expectedStory = story
        expectedStory.chapterIndex = expectedIndex
        expectedStory.scrollOffset = 0

        #expect(story.openingChapter(at: index) == expectedStory)
    }

    @Test
    func openingChapter_noChapters_opensFirst() {
        #expect(Story().openingChapter(at: 3).chapterIndex == 0)
    }

    // MARK: - Scroll offset

    @Test(arguments: [(100, nil), (101, nil), (102, 102), (0, 0)] as [(CGFloat, CGFloat?)])
    func unsavedScrollOffset_ignoresMovesOfOnePointOrLess(currentOffset: CGFloat, expected: CGFloat?) {
        let state = ReaderState.arrange(story: .arrange(scrollOffset: 100), currentScrollOffset: currentOffset)

        #expect(state.unsavedScrollOffset == expected)
    }

    @Test
    func unsavedScrollOffset_noStory_isNil() {
        #expect(ReaderState.arrange(currentScrollOffset: 100).unsavedScrollOffset == nil)
    }

    // MARK: - Menu overlay

    @Test(arguments: [
        (.closed, 0, 0),
        (.closed, 140, 0.15),
        (.closed, -140, 0.15),
        (.closed, 500, 0.3),
        (.storyOpen, 0, 0.3),
        (.storyOpen, -140, 0.15),
        (.storyOpen, -500, 0),
        (.storyOpen, 140, 0.3),
        (.settingsOpen, 0, 0.3),
        (.settingsOpen, 140, 0.15),
        (.settingsOpen, 500, 0),
        (.settingsOpen, -140, 0.3),
    ] as [(MenuStatus, CGFloat, Double)])
    func menuOverlayOpacity(menuStatus: MenuStatus, dragOffset: CGFloat, expected: Double) {
        let state = ReaderState.arrange(menuStatus: menuStatus, dragOffset: dragOffset)

        #expect(abs(state.menuOverlayOpacity - expected) < 0.0001)
    }

    // MARK: - Background

    @Test
    func dimmingColor_contrastsWithThemeText() {
        #expect(PapyrusColorSchemeName.midnight.scheme.dimmingColor == .black)
        #expect(PapyrusColorSchemeName.parchment.scheme.dimmingColor == .white)
    }
}
