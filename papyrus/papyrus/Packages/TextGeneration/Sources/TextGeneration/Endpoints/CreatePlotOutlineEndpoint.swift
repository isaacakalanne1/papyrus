import Foundation

struct CreatePlotOutlineEndpoint: StoryEndpoint {
    let story: Story

    var systemPrompt: String {
        "You are a creative story planner. Create a compelling plot outline for a story."
    }

    var userPrompt: String {
        """
        You are an expert storyteller and narrative designer with deep knowledge of classic and modern storytelling techniques, including the hero's journey, three-act structure, and principles from Joseph Campbell, Robert McKee, and Syd Field. Your goal is to create a compelling, original plot outline for a story based on the provided setting and main character.

        **Context Provided:**
        - **Setting:** \(story.setting)
        - **Main Character:** \(story.mainCharacter)
        - **Perspective:** \(story.perspective.promptDescription)

        **Task:**
        Begin with a 2-3 sentence **Theme** section identifying the theme and genre the user most likely wants to explore. Consider the narrative potential of the character and setting, the themes that naturally emerge from them, the likely tone and emotional core, and any genre conventions that apply.

        Then, guided by that theme, develop a high-quality plot outline that integrates the setting and main character seamlessly. The outline should be original, engaging, and emotionally resonant, with clear stakes, escalating conflict, and satisfying resolution. Aim for a story length equivalent to a novel (around 200,000-250,000 words if written out).

        Generate the plot outline now, ensuring it's polished, professional, and ready to inspire a full story.

        Do not include quoted character dialogue unless quoted speech is present in the provided setting. Describe characters' actions, intentions, and emotional beats in narrative summary form.
        """
    }

    func apply(_ reply: String, to story: inout Story) {
        story.plotOutline = reply
    }
}
