//
//  ChapterFooter.swift
//  Reader
//

/// What the reader sees below the chapter text.
enum ChapterFooter: Equatable {
    case generationFailed(retryAction: ReaderAction)
    case writingNextChapter
    case createSequel
    case nextChapter
}
