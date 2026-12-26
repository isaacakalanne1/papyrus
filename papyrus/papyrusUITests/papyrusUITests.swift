//
//  papyrusUITests.swift
//  papyrusUITests
//
//  Created by Isaac Akalanne on 26/09/2025.
//

import XCTest

final class papyrusUITests: XCTestCase {
    private let timeout: TimeInterval = 60
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiTesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    func testLaunchShowsHomeScreen() {
        XCTAssertTrue(element("primaryButton.newStory").waitForExistence(timeout: timeout))
        XCTAssertTrue(element("menuButton.settings").exists)
        XCTAssertTrue(element("menuButton.menu").exists)
    }

    func testNewStorySheetOpensAndCloses() {
        openNewStoryForm()
        XCTAssertTrue(element("newStoryForm.mainCharacter").exists)
        XCTAssertTrue(element("newStoryForm.settingDetails").exists)

        element("menuButton.close").tap()

        XCTAssertTrue(waitUntil(element("newStoryForm.title"), \.exists, is: false))
        XCTAssertTrue(element("primaryButton.newStory").isHittable)
    }

    func testCreateStoryWithEmptyFieldsShowsHints() {
        openNewStoryForm()

        element("primaryButton.createStory").tap()

        XCTAssertTrue(app.staticTexts["Please provide a main character for your story"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.staticTexts["Add some details about the setting"].exists)
        XCTAssertTrue(element("newStoryForm.title").exists)
    }

    func testCreatingStoryShowsGeneratedChapter() {
        createStory()

        XCTAssertTrue(storyContent(containing: "Stubbed chapter 1. Ada Lovelace set out into a clockwork city."))
        XCTAssertEqual(element("chapterNavigation.indicator").label, "Chapter 1 of 5")
    }

    func testNextChapterCreatesAndShowsSecondChapter() {
        createStory()

        createAndOpenSecondChapter()

        XCTAssertTrue(storyContent(containing: "Stubbed chapter 2."))
        XCTAssertTrue(waitUntil(element("chapterNavigation.indicator"), \.label, is: "Chapter 2 of 5"))
    }

    func testSubscriptionSheetAppearsAfterFreeChapterLimit() {
        createStory()
        createAndOpenSecondChapter()

        tapNextChapter()

        XCTAssertTrue(element("subscription.title").waitForExistence(timeout: timeout))
    }

    func testSubscribingOnLatestChapterWritesNextChapter() {
        createStory()
        createAndOpenSecondChapter()
        tapNextChapter()

        let subscribe = element("subscription.subscribe")
        XCTAssertTrue(subscribe.waitForExistence(timeout: timeout))
        subscribe.tap()
        XCTAssertTrue(app.staticTexts["You're subscribed!"].waitForExistence(timeout: timeout))
        dismissSubscriptionSheet()

        let next = element("menuButton.next")
        XCTAssertTrue(waitUntil(next, \.isEnabled, is: true))
        XCTAssertTrue(waitUntil(next, \.isHittable, is: true))
        next.tap()

        XCTAssertTrue(storyContent(containing: "Stubbed chapter 3."))
    }

    func testSettingsTextSizeCanBeChanged() {
        XCTAssertTrue(element("menuButton.settings").waitForExistence(timeout: timeout))
        element("menuButton.settings").tap()

        let medium = element("settings.textSize.medium")
        let large = element("settings.textSize.large")
        XCTAssertTrue(waitUntil(large, \.isHittable, is: true))
        XCTAssertTrue(medium.isSelected)
        XCTAssertFalse(large.isSelected)

        large.tap()

        XCTAssertTrue(waitUntil(large, \.isSelected, is: true))
        XCTAssertFalse(medium.isSelected)
    }

    // MARK: - Helpers

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }

    private func waitUntil<Value: Equatable>(
        _ element: XCUIElement,
        _ keyPath: KeyPath<XCUIElement, Value>,
        is value: Value
    ) -> Bool {
        element.wait(for: keyPath, toEqual: value, timeout: timeout)
    }

    private func openNewStoryForm() {
        let newStory = element("primaryButton.newStory")
        XCTAssertTrue(newStory.waitForExistence(timeout: timeout))
        newStory.tap()
        XCTAssertTrue(element("newStoryForm.title").waitForExistence(timeout: timeout))
    }

    private func createStory() {
        openNewStoryForm()

        type("Ada Lovelace", into: element("newStoryForm.mainCharacter"))
        type("a clockwork city", into: element("newStoryForm.settingDetails"))

        let done = app.buttons["Done"]
        if done.exists { done.tap() }

        element("primaryButton.createStory").tap()

        XCTAssertTrue(element("story.content").waitForExistence(timeout: timeout))
    }

    private func type(_ text: String, into field: XCUIElement) {
        field.tap()
        let isFocused = expectation(for: NSPredicate(format: "hasKeyboardFocus == true"), evaluatedWith: field)
        wait(for: [isFocused], timeout: timeout)
        field.typeText(text)
    }

    private func createAndOpenSecondChapter() {
        tapNextChapter()
        XCTAssertTrue(waitUntil(element("menuButton.next"), \.isEnabled, is: true))
        tapNextChapter()
    }

    private func dismissSubscriptionSheet() {
        let title = element("subscription.title")
        title.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 0.1, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
        XCTAssertTrue(waitUntil(title, \.exists, is: false))
    }

    private func tapNextChapter() {
        let nextChapter = element("primaryButton.nextChapter")
        XCTAssertTrue(waitUntil(nextChapter, \.isHittable, is: true))
        XCTAssertTrue(waitUntil(nextChapter, \.isEnabled, is: true))
        nextChapter.tap()
    }

    private func storyContent(containing text: String) -> Bool {
        let predicate = NSPredicate(format: "identifier == 'story.content' AND label CONTAINS %@", text)
        return app.staticTexts.matching(predicate).firstMatch.waitForExistence(timeout: timeout)
    }
}
