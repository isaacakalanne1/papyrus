import PapyrusStyleKit
import SwiftUI

struct FormFieldView: View {
    @Environment(\.readerFocusedField) var focusedField
    @Environment(\.papyrusColorScheme) private var colorScheme
    let label: String
    let placeholder: String
    @Binding var text: String
    let equals: ReaderField
    let showHint: Bool
    let hintText: String?
    let fontName: String
    let onSubmit: (() -> Void)?
    @State private var pulseAnimation = false
    /// What the user has typed. The store applies updates a moment later, so showing its value
    /// directly would put old text back and lose characters typed in the meantime.
    @State private var draft: String

    init(
        label: String,
        placeholder: String,
        text: Binding<String>,
        equals: ReaderField,
        showHint: Bool = false,
        hintText: String? = nil,
        fontName: String = "Georgia",
        onSubmit: (() -> Void)? = nil
    ) {
        self.label = label
        self.placeholder = placeholder
        _text = text
        _draft = State(initialValue: text.wrappedValue)
        self.equals = equals
        self.showHint = showHint
        self.hintText = hintText
        self.onSubmit = onSubmit
        self.fontName = fontName
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.custom(fontName, size: 14))
                .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme))

            TextField(
                text: $draft,
                prompt: Text(placeholder)
                    .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme)),
                axis: .vertical
            ) { EmptyView() }
                .ifLet(focusedField) { view, focusedField in
                    view.focused(focusedField, equals: equals)
                }
                .font(.custom(fontName, size: 16))
                .foregroundColor(PapyrusColor.textPrimary.color(in: colorScheme))
                .lineLimit(3, reservesSpace: true)
                .accessibilityIdentifier("newStoryForm.\(equals)")
                .padding(12)
                .background {
                    ZStack {
                        // Normal background
                        RoundedRectangle(cornerRadius: 8)
                            .fill(PapyrusColor.iconPrimary.color(in: colorScheme).opacity(0.1))

                        // Hint glow effect
                        if showHint {
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            PapyrusColor.textSecondary.color(in: colorScheme).opacity(0.4),
                                            PapyrusColor.textSecondary.color(in: colorScheme).opacity(0.6),
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 2
                                )
                                .scaleEffect(pulseAnimation ? 1.02 : 1.0)
                                .opacity(pulseAnimation ? 0.8 : 1.0)
                                .animation(
                                    .easeInOut(duration: 0.8).repeatWhile(showHint, autoreverses: true),
                                    value: pulseAnimation
                                )
                        }
                    }
                }
                .submitLabel(.return)
                .onSubmit {
                    onSubmit?()
                }

            // Hint text
            if showHint, let hintText = hintText {
                Text(hintText)
                    .font(.custom(fontName, size: 13))
                    .foregroundColor(PapyrusColor.textSecondary.color(in: colorScheme).opacity(0.8))
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .top)),
                        removal: .opacity
                    ))
                    .animation(.easeInOut(duration: 0.3), value: showHint)
            }
        }
        .onChange(of: draft) { _, newValue in
            text = newValue
        }
        .onChange(of: showHint) { _, newValue in
            if newValue {
                pulseAnimation = true
            } else {
                pulseAnimation = false
            }
        }
    }
}

// Helper extension for repeating animations
extension Animation {
    func repeatWhile(_ condition: Bool, autoreverses: Bool = true) -> Animation {
        condition ? repeatForever(autoreverses: autoreverses) : self
    }
}
