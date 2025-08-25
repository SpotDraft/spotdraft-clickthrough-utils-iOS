import SwiftUI

/**
 A reusable and self-contained SwiftUI view for displaying a single policy.
 
 This view is designed to be highly versatile. It can render a policy with or without a checkbox,
 making it adaptable for different clickwrap `displayType`s (`singleCheckbox`, `multipleCheckboxes`, `inline`).
 It takes an `AttributedString` to render rich text with embedded, tappable hyperlinks and handles
 its own styling based on its `isChecked` state. All user interactions are delegated via the `onTap` closure.
 */
struct PolicyRow: View {
        
    /// The acceptance state of the policy, which determines the checkbox's appearance.
    let isChecked: Bool
    /// The rich text to display, complete with styles and hyperlinks.
    let text: AttributedString
    /// A flag to control the visibility of the checkbox icon.
    let showCheckbox: Bool
    /// A closure that is executed when the user taps on the view.
    let onTap: () -> Void
        
    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 16) {
                // Conditionally include the checkbox icon in the layout.
                if showCheckbox {
                    checkboxIcon
                }
                
                // The main text view that renders the styled policy string.
                Text(finalStyledText)
                    .font(.body)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain) // Use .plain to allow the content's styling (like link colors) to show through.
        .accessibilityElement(children: .combine)
        .accessibilityLabel(text.description) // Provide a plain text label for VoiceOver.
        // LOCALIZED: Accessibility values for checked/unchecked states.
        .accessibilityValue(showCheckbox ? (isChecked ? "Checked" : "Unchecked") : "")
    }
        
    /// A computed property for the checkbox icon, which visually represents the `isChecked` state.
    private var checkboxIcon: some View {
        Image(systemName: isChecked ? "checkmark.square.fill" : "square")
            .font(.title3)
            .fontWeight(.semibold)
            .foregroundStyle(isChecked ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            .padding(.top, 2) // A minor vertical adjustment for better alignment with the text.
            .frame(width: 24, alignment: .center)
    }
        
    /// A computed property that takes the input `AttributedString` and applies final styling.
    private var finalStyledText: AttributedString {
        var newAttributedString = self.text
        let fullRange = newAttributedString.startIndex..<newAttributedString.endIndex
        
        // Apply base styles for font and text color. The text color fades if the checkbox is visible and unchecked.
        newAttributedString[fullRange].font = .body
        newAttributedString[fullRange].foregroundColor = showCheckbox
            ? (isChecked ? .primary : .secondary)
            : .primary
        
        // Iterate through the runs of the attributed string to ensure any embedded links
        // retain their distinct accent color and underline style, overriding the base color.
        newAttributedString.runs.forEach { run in
            if run.link != nil {
                newAttributedString[run.range].foregroundColor = .accentColor
                newAttributedString[run.range].underlineStyle = .single
            }
        }
        return newAttributedString
    }
}
