//
//  PrimaryButtonType.swift
//  Reader
//
//  Created by Isaac Akalanne on 03/10/2025.
//

import Foundation

enum PrimaryButtonType {
    case newStory
    case nextChapter
    case createSequel
    case createStory
    case reuseDetails

    var title: String {
        switch self {
        case .newStory: return "New Story"
        case .nextChapter: return "Next Chapter"
        case .createSequel: return "Create Sequel"
        case .createStory: return "Create Story"
        case .reuseDetails: return "Use These Details"
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .newStory: return "primaryButton.newStory"
        case .nextChapter: return "primaryButton.nextChapter"
        case .createSequel: return "primaryButton.createSequel"
        case .createStory: return "primaryButton.createStory"
        case .reuseDetails: return "primaryButton.reuseDetails"
        }
    }

    var icon: String {
        switch self {
        case .newStory: return "plus.circle.fill"
        case .nextChapter: return "book.pages"
        case .createSequel: return "book.closed"
        case .createStory: return "pencil.and.ruler"
        case .reuseDetails: return "arrow.right.circle.fill"
        }
    }
}
