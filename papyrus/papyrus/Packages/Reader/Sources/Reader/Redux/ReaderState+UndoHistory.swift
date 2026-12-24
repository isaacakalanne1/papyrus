//
//  ReaderState+UndoHistory.swift
//  Reader
//

import TextGeneration

extension ReaderState {
    mutating func undoChapter() {
        guard let story, story.chapters.count > 1, let undoneChapter = story.chapters.last else { return }
        self.story?.chapters.removeLast()
        undoneChapters.append(undoneChapter)
        interactiveInputText = undoneChapter.inputText
    }

    mutating func redoChapter() {
        guard let chapter = undoneChapters.popLast() else { return }
        story?.chapters.append(chapter)
        interactiveInputText = undoneChapters.last?.inputText ?? ""
    }
}

private extension Chapter {
    var inputText: String {
        switch action {
        case let .next(text): text
        case nil: ""
        }
    }
}
