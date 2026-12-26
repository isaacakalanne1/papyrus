//
//  StoryContentView.swift
//  Reader
//
//  Created by Isaac Akalanne on 29/09/2025.
//

import PapyrusStyleKit
import SwiftUI
import TextGeneration

struct StoryContentView: View {
    let story: Story
    @EnvironmentObject var store: ReaderStore
    @Environment(\.papyrusColorScheme) private var colorScheme

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        scrollOffsetObserver
                        chapterText
                        ChapterFooterView(story: story)
                    }
                }
                .onChange(of: story.chapterIndex) {
                    proxy.scrollTo(Self.chapterTextId, anchor: .top)
                    store.dispatch(.setCurrentScrollOffset(0))
                    writeNextChapterIfNeeded()
                }
            }

            MenuButton(type: .close) {
                store.dispatch(.setStory(nil))
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { ReadingBackground(context: .story) }
        .onAppear(perform: writeNextChapterIfNeeded)
        .onChange(of: store.state.settingsState.isSubscribed, writeNextChapterIfNeeded)
        .task(id: story.id, saveScrollOffsetPeriodically)
    }

    // MARK: - Subviews

    private static let chapterTextId = "content"

    private var scrollOffsetObserver: some View {
        ScrollOffsetObserverView(
            onOffsetChange: { store.dispatch(.setCurrentScrollOffset($0)) },
            restoreOffset: story.scrollOffset,
            storyId: story.id
        )
        .frame(height: 0)
    }

    private var chapterText: some View {
        Text(story.chapters[story.chapterIndex].content)
            .font(.custom(store.state.settingsState.selectedFontName, size: store.state.settingsState.selectedTextSize.fontSize))
            .lineSpacing(8)
            .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
            .padding(.horizontal, 32)
            .padding(.top, 40)
            .padding(.bottom, store.state.isLoading ? 0 : 40)
            .accessibilityIdentifier("story.content")
            .id(Self.chapterTextId)
    }

    // MARK: - Actions

    private func writeNextChapterIfNeeded() {
        if store.state.shouldWriteNextChapter(of: story) {
            store.dispatch(.createChapter(story))
        }
    }

    @Sendable
    private func saveScrollOffsetPeriodically() async {
        while (try? await Task.sleep(for: .seconds(5))) != nil {
            if let offset = store.state.unsavedScrollOffset {
                store.dispatch(.updateScrollOffset(offset))
            }
        }
    }
}
