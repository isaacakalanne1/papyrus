//
//  Story+Sequel.swift
//  Reader
//

import Foundation
import Settings
import TextGeneration

extension Story {
    func makeSequel(mainCharacter: String, setting: String, perspective: StoryPerspective) -> Story {
        var sequel = self
        sequel.id = UUID()
        sequel.prequelIds.append(id)
        sequel.sequelIds = []
        sequel.title = ""
        sequel.mainCharacter = mainCharacter
        sequel.setting = setting
        sequel.perspective = perspective
        sequel.maxNumberOfChapters = 0
        sequel.chapters = []
        sequel.chapterIndex = 0
        sequel.scrollOffset = 0
        return sequel
    }
}
