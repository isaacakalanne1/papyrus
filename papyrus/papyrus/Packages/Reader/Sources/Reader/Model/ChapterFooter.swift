//
//  ChapterFooter.swift
//  Reader
//

enum ChapterFooter: Equatable {
    case generationFailed(retryAction: ReaderAction)
    case writingNextChapter
    case createSequel
    case nextChapter
}
