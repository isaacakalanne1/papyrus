//
//  ReaderStateUndoHistoryTests.swift
//  ReaderTests
//

@testable import Reader
import Testing
import TextGeneration

struct ReaderStateUndoHistoryTests {
    private let opening = Chapter(content: "Opening")
    private let run = Chapter(content: "Ran", action: .next("Run"))
    private let hide = Chapter(content: "Hid", action: .next("Hide"))
    private let unprompted = Chapter(content: "Then")

    @Test
    func undoChapter_movesLastChapterToHistoryAndRestoresItsInput() {
        var state = makeState(chapters: [opening, run])

        state.undoChapter()

        #expect(state.story?.chapters == [opening])
        #expect(state.undoneChapters == [run])
        #expect(state.interactiveInputText == "Run")
    }

    @Test
    func undoChapter_chapterWithoutInput_clearsInput() {
        var state = makeState(chapters: [opening, unprompted], inputText: "Draft")

        state.undoChapter()

        #expect(state.undoneChapters == [unprompted])
        #expect(state.interactiveInputText.isEmpty)
    }

    @Test
    func undoChapter_onlyOpeningChapter_changesNothing() {
        let initialState = makeState(chapters: [opening], inputText: "Draft")
        var state = initialState

        state.undoChapter()

        #expect(state == initialState)
    }

    @Test
    func undoChapter_noStory_changesNothing() {
        var state = ReaderState(interactiveInputText: "Draft")

        state.undoChapter()

        #expect(state == ReaderState(interactiveInputText: "Draft"))
    }

    @Test
    func redoChapter_restoresChaptersInOrderWithTheNextInput() {
        let initialState = makeState(chapters: [opening, run, hide])
        var state = initialState
        state.undoChapter()
        state.undoChapter()

        state.redoChapter()
        #expect(state.story?.chapters == [opening, run])
        #expect(state.undoneChapters == [hide])
        #expect(state.interactiveInputText == "Hide")

        state.redoChapter()
        #expect(state == initialState)
    }

    @Test
    func redoChapter_nothingUndone_changesNothing() {
        let initialState = makeState(chapters: [opening], inputText: "Draft")
        var state = initialState

        state.redoChapter()

        #expect(state == initialState)
    }

    private func makeState(chapters: [Chapter], inputText: String = "") -> ReaderState {
        ReaderState(story: Story(chapters: chapters, mode: .interactive), interactiveInputText: inputText)
    }
}
