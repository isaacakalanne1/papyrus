//
//  UITestingEnvironment.swift
//  papyrus
//
//  Created by Isaac Akalanne on 22/12/2026.
//

#if DEBUG
    import Foundation
    import Reader
    import Settings
    import StoreKit
    import Subscription
    import TextGeneration

    /// UI-testing mode, enabled by launching the app with `-uiTesting`.
    /// Swaps every network- or disk-backed dependency for an in-memory stub, so UI tests
    /// never call Firebase, OpenRouter or the App Store and always start from a clean state.
    enum UITesting {
        static let launchArgument = "-uiTesting"

        static var isEnabled: Bool {
            ProcessInfo.processInfo.arguments.contains(launchArgument)
        }

        static func makeReaderEnvironment() -> ReaderEnvironmentProtocol {
            let settingsEnvironment = SettingsEnvironment(dataStore: InMemorySettingsDataStore())
            let subscriptionEnvironment = SubscriptionEnvironment(
                repository: SubscriptionRepository(service: StubSubscriptionService()),
                settingsEnvironment: settingsEnvironment
            )
            return ReaderEnvironment(
                dataStore: InMemoryReaderDataStore(),
                textGenerationEnvironment: TextGenerationEnvironment(repository: StubTextGenerationRepository()),
                settingsEnvironment: settingsEnvironment,
                subscriptionEnvironment: subscriptionEnvironment
            )
        }
    }

    /// Returns canned AI output instantly.
    struct StubTextGenerationRepository: TextGenerationRepositoryProtocol {
        static let numberOfChapters = 5

        func createStoryTheme(story: Story) async throws -> Story { story }
        func createPlotOutline(story: Story) async throws -> Story { story }
        func condensePlotOutline(story: Story) async throws -> Story { story }
        func createSequelPlotOutline(story: Story, previousStory _: Story) async throws -> Story { story }
        func createChapterBreakdown(story: Story) async throws -> Story { story }

        func parseChapterSummaries(story originalStory: Story) async throws -> Story {
            var story = originalStory
            story.chapterSummaries = (1 ... Self.numberOfChapters).map {
                ChapterSummary(chapterNumber: $0, summary: "Summary of chapter \($0)")
            }
            return story
        }

        func getStoryDetails(story originalStory: Story) async throws -> Story {
            var story = originalStory
            story.maxNumberOfChapters = Self.numberOfChapters
            return story
        }

        func getChapterTitle(story originalStory: Story) async throws -> Story {
            var story = originalStory
            story.title = "A Stubbed Tale"
            return story
        }

        func createChapter(story originalStory: Story) async throws -> Story {
            var story = originalStory
            story.chapters.append(.init(content: Self.chapterContent(number: story.chapters.count + 1, story: story)))
            return story
        }

        func generateParagraph(story originalStory: Story, sentenceCount _: Int) async throws -> Story {
            var story = originalStory
            let content = Self.chapterContent(number: story.chapters.count, story: story)
            if story.chapters.isEmpty {
                story.chapters.append(.init(content: content))
            } else {
                story.chapters[story.chapters.count - 1].content = content
            }
            return story
        }

        private static func chapterContent(number: Int, story: Story) -> String {
            "Stubbed chapter \(number). \(story.mainCharacter) set out into \(story.setting)."
        }
    }

    /// Never subscribed and has no products, so the subscription gate is always hit.
    struct StubSubscriptionService: SubscriptionServiceProtocol {
        func fetchProducts() async throws -> [Product] { throw SubscriptionError.productNotFound }
        func purchase(product _: Product) async throws -> Transaction { throw SubscriptionError.purchaseFailed }
        func restorePurchases() async throws -> [Transaction] { [] }
        func checkSubscriptionStatus() async -> Bool { false }
        func currentSubscription() async -> Product.SubscriptionInfo.Status? { nil }
        func startTransactionListener() async {}
    }

    actor InMemoryReaderDataStore: ReaderDataStoreProtocol {
        private var stories: [UUID: Story] = [:]
        private var storyIds: [UUID] = []

        func saveStory(_ story: Story) async throws {
            stories[story.id] = story
            if !storyIds.contains(story.id) {
                storyIds.append(story.id)
            }
        }

        func loadStory(withId id: UUID) async throws -> Story? { stories[id] }
        func getAllSavedStoryIds() async throws -> [UUID] { storyIds }

        func deleteStory(withId id: UUID) async throws {
            stories[id] = nil
            storyIds.removeAll { $0 == id }
        }
    }

    actor InMemorySettingsDataStore: SettingsDataStoreProtocol {
        private var settings = SettingsState()

        func saveSettings(_ settings: SettingsState) async throws {
            self.settings = settings
        }

        func loadSettings() async throws -> SettingsState { settings }
    }
#endif
