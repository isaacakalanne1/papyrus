//
//  NewStoryForm.swift
//  Reader
//
//  Created by Isaac Akalanne on 27/09/2025.
//

import SwiftUI

struct NewStoryForm: View {
    @EnvironmentObject var store: ReaderStore
    @FocusState private var focusedField: ReaderField?
    @State private var hintedFields: Set<ReaderField> = []

    private var fontName: String {
        store.state.settingsState.selectedFontName
    }

    var body: some View {
        VStack(spacing: 20) {
            NewStoryFormHeader(
                title: store.state.isSequelMode ? "Create Sequel" : "New Story",
                fontName: fontName,
                onClose: close
            )
            mainCharacterField
            settingDetailsField
            options
            submitButton
            Spacer()
        }
        .padding(24)
        .environment(\.readerFocusedField, $focusedField)
        .onChange(of: store.state.focusedField) { _, newValue in
            focusedField = newValue
        }
        .onChange(of: focusedField) { _, newValue in
            if store.state.focusedField != newValue {
                store.dispatch(.setFocusedField(newValue))
            }
        }
        .onChange(of: store.state.blankStoryFormFields) { _, blankFields in
            showHints(for: hintedFields.intersection(blankFields))
        }
        .background(PopupCardBackground())
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    store.dispatch(.setFocusedField(nil))
                }
            }
        }
        .onTapGesture {
            store.dispatch(.setFocusedField(nil))
        }
    }

    private var mainCharacterField: some View {
        FormFieldView(
            label: "Main Character",
            placeholder: "E.g, Sherlock Holmes",
            text: Binding(
                get: { store.state.mainCharacter },
                set: { store.dispatch(.updateMainCharacter($0)) }
            ),
            equals: .mainCharacter,
            showHint: hintedFields.contains(.mainCharacter),
            hintText: "Please provide a main character for your story",
            fontName: fontName
        ) {
            store.dispatch(.setFocusedField(.settingDetails))
        }
    }

    private var settingDetailsField: some View {
        FormFieldView(
            label: "Setting & Details",
            placeholder: "E.g, Living in Los Angeles, has famous superheroes as clients",
            text: Binding(
                get: { store.state.setting },
                set: { store.dispatch(.updateSetting($0)) }
            ),
            equals: .settingDetails,
            showHint: hintedFields.contains(.settingDetails),
            hintText: "Add some details about the setting",
            fontName: fontName
        ) {
            store.dispatch(.setFocusedField(nil))
        }
    }

    private var options: some View {
        StoryFormOptions(
            perspective: Binding(
                get: { store.state.settingsState.perspective },
                set: { store.dispatch(.updatePerspective($0)) }
            ),
            storyMode: Binding(
                get: { store.state.settingsState.storyMode },
                set: { store.dispatch(.setInteractiveMode($0)) }
            ),
            fontName: fontName
        )
    }

    private var submitButton: some View {
        PrimaryButton(
            type: store.state.isSequelMode ? .createSequel : .createStory,
            size: .medium,
            isLoading: store.state.isLoading,
            fontName: fontName,
            action: submit
        )
    }

    private func submit() {
        if let action = store.state.storyFormAction {
            store.dispatch(action)
        } else {
            showHints(for: store.state.blankStoryFormFields)
        }
    }

    private func close() {
        store.dispatch(.setShowStoryForm(false))
        store.dispatch(.setIsSequelMode(false))
        store.dispatch(.setFocusedField(nil))
    }

    private func showHints(for fields: Set<ReaderField>) {
        withAnimation(.easeInOut(duration: 0.3)) {
            hintedFields = fields
        }
    }
}
