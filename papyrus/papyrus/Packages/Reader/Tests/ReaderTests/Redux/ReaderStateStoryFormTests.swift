//
//  ReaderStateStoryFormTests.swift
//  ReaderTests
//

@testable import Reader
import ReaderMocks
import Settings
import Testing

struct ReaderStateStoryFormTests {
    @Test(arguments: [
        ("", "", [.mainCharacter, .settingDetails]),
        (" ", "\n\t ", [.mainCharacter, .settingDetails]),
        ("", "London", [.mainCharacter]),
        ("Ada", " \n", [.settingDetails]),
        (" Ada ", "London", []),
    ] as [(String, String, Set<ReaderField>)])
    func blankStoryFormFields_ignoresWhitespace(mainCharacter: String, setting: String, expected: Set<ReaderField>) {
        let state = ReaderState.arrange(mainCharacter: mainCharacter, setting: setting)

        #expect(state.blankStoryFormFields == expected)
    }

    @Test(arguments: [("", ""), ("Ada", " "), ("\n", "London")], [true, false])
    func storyFormAction_blankField_isNil(fields: (String, String), isSequelMode: Bool) {
        let state = ReaderState.arrange(mainCharacter: fields.0, setting: fields.1, isSequelMode: isSequelMode)

        #expect(state.storyFormAction == nil)
    }

    @Test(arguments: [StoryMode.story, .interactive])
    func storyFormAction_newStory_createsStoryInSelectedMode(mode: StoryMode) {
        let state = ReaderState.arrange(
            mainCharacter: "Ada",
            setting: "London",
            settingsState: SettingsState(storyMode: mode)
        )

        #expect(state.storyFormAction == .createStory(mode))
    }

    @Test
    func storyFormAction_sequelMode_createsSequel() {
        let state = ReaderState.arrange(mainCharacter: "Ada", setting: "London", isSequelMode: true)

        #expect(state.storyFormAction == .createSequel)
    }
}
