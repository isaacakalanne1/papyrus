//
//  ChapterFooterView.swift
//  Reader
//

import SwiftUI
import TextGeneration

/// Sits below the chapter text and shows what the reader can do next.
struct ChapterFooterView: View {
    let story: Story
    @EnvironmentObject var store: ReaderStore

    private var fontName: String {
        store.state.settingsState.selectedFontName
    }

    var body: some View {
        switch store.state.chapterFooter(for: story) {
        case let .generationFailed(failedAction):
            GenerationErrorView(
                fontName: fontName,
                onRetry: { store.dispatch(.retryGeneration(failedAction)) },
                onDismiss: { store.dispatch(.dismissGenerationError) }
            )
            .padding(.bottom, 30)

        case .writingNextChapter:
            ChapterLoadingIndicator(fontName: fontName)

        case .createSequel:
            button(.createSequel, action: openSequelForm)

        case .nextChapter:
            button(.nextChapter) {
                store.dispatch(story.nextChapterAction)
            }
        }
    }

    private func button(_ type: PrimaryButtonType, action: @escaping () -> Void) -> some View {
        PrimaryButton(
            type: type,
            isLoading: store.state.isLoading,
            fontName: fontName,
            action: action
        )
        .padding(.bottom, 30)
    }

    private func openSequelForm() {
        store.dispatch(.setIsSequelMode(true))
        store.dispatch(.updateMainCharacter(story.mainCharacter))
        store.dispatch(.updateSetting(""))
        store.dispatch(.setShowStoryForm(true))
        store.dispatch(.setFocusedField(.settingDetails))
    }
}
