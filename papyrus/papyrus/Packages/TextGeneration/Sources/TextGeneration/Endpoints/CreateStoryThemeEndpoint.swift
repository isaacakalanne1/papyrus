import Foundation

struct CreateStoryThemeEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a creative story theme analyzer. Identify the core theme and genre of a story based on the main character and setting."
    }

    var userPrompt: String {
        """
        You are an expert in narrative themes and genres. Your task is to analyze the provided main character and setting to identify the most likely story theme the user wants to explore.

        **Context Provided:**
        - **Main Character:** \(story.mainCharacter)
        - **Setting:** \(story.setting)
        - **Perspective:** \(story.perspective.promptDescription)

        **Task:**
        Based on these elements, provide a concise description of the story's theme and genre. Consider:
        - The implicit narrative potential in the character/setting combination
        - Common themes that naturally emerge from these elements
        - The likely tone and emotional core of the story
        - Genre conventions that might apply

        Provide a 2-3 sentence theme description that captures the essence of what this story will likely explore.
        """
    }

    func apply(_ reply: String, to story: inout Story) {
        story.themeDescription = reply
    }
}
