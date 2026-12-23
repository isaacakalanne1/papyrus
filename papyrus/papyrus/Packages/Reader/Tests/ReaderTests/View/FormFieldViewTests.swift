//
//  FormFieldViewTests.swift
//  ReaderTests
//

@testable import Reader
import SwiftUI
import Testing
import UIKit

@MainActor
struct FormFieldViewTests {
    private let store: LateStore
    private let window: UIWindow
    private let field: UITextView

    init() async throws {
        store = LateStore(text: "Ada")
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = UIHostingController(rootView: StoreBackedField(store: store))
        window.makeKeyAndVisible()
        try await Self.wait { [window] in window.firstTextView != nil }
        field = try #require(window.firstTextView)
    }

    @Test
    func field_opens_showsTextFromStore() {
        #expect(field.text == "Ada")
    }

    @Test
    func typing_sendsEachChangeToStore() async throws {
        try await type(" Love")
        try await type("lace")

        #expect(store.pendingUpdates == ["Ada Love", "Ada Lovelace"])
    }

    @Test
    func lateStoreUpdate_keepsNewerTypedText() async throws {
        try await type(" Love")
        try await type("lace")

        try await applyNextUpdate()
        #expect(store.text == "Ada Love")
        #expect(field.text == "Ada Lovelace")

        try await applyNextUpdate()
        #expect(store.text == "Ada Lovelace")
        #expect(field.text == "Ada Lovelace")
    }

    private func type(_ text: String) async throws {
        let updateCount = store.pendingUpdates.count
        field.insertText(text)
        try await Self.wait { store.pendingUpdates.count > updateCount }
    }

    private func applyNextUpdate() async throws {
        try #require(!store.pendingUpdates.isEmpty)
        store.text = store.pendingUpdates.removeFirst()
        try await Task.sleep(for: .milliseconds(200))
    }

    private static func wait(until condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now + .seconds(10)
        while !condition(), ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
    }
}

@MainActor
private final class LateStore: ObservableObject {
    @Published var text: String
    var pendingUpdates: [String] = []

    init(text: String) {
        self.text = text
    }
}

private struct StoreBackedField: View {
    @ObservedObject var store: LateStore

    var body: some View {
        FormFieldView(
            label: "Main Character",
            placeholder: "",
            text: Binding(get: { store.text }, set: { store.pendingUpdates.append($0) }),
            equals: .mainCharacter
        )
    }
}

private extension UIView {
    var firstTextView: UITextView? {
        self as? UITextView ?? subviews.lazy.compactMap(\.firstTextView).first
    }
}
