//
//  ReaderState+StoryForm.swift
//  Reader
//

import Foundation

extension ReaderState {
    var blankStoryFormFields: Set<ReaderField> {
        var fields: Set<ReaderField> = []
        if mainCharacter.isBlank { fields.insert(.mainCharacter) }
        if setting.isBlank { fields.insert(.settingDetails) }
        return fields
    }

    var storyFormAction: ReaderAction? {
        guard blankStoryFormFields.isEmpty else { return nil }
        return isSequelMode ? .createSequel : .createStory(settingsState.storyMode)
    }
}

private extension String {
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
