import SwiftUI

/**
 A reusable and self-contained SwiftUI view for displaying a single policy.
 
 This view is designed to be versatile, rendering a policy with or without a checkbox based on its
 configuration. It accepts an `AttributedString` to display rich text with embedded hyperlinks and
 handles its own styling based on its `isChecked` state. User interactions are delegated via the `onTap` closure.
 */
struct PolicyRow: View {
        
    // MARK: - Properties
    
    /// The acceptance state of the policy, which determines the checkbox's appearance.
    let isChecked: Bool
    
    /// The rich text to display, complete with styles and hyperlinks.
    let text: AttributedString
    
    /// A flag to control the visibility of the checkbox icon.
    let showCheckbox: Bool
    
    /// A closure that is executed when the user taps on the view.
    let onTap: () -> Void
    
    // MARK: - Body
        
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
        // Use .plain to allow the content's styling (like link colors) to show through.
        .buttonStyle(.plain)
        // Combine all child elements into a single accessibility element for VoiceOver.
        .accessibilityElement(children: .combine)
        // Provide a plain text description for the accessibility label.
        .accessibilityLabel(text.description)
        // Announce the checked/unchecked state if the checkbox is visible.
        .accessibilityValue(showCheckbox ? (isChecked ? "Checked" : "Unchecked") : "")
    }
    
    // MARK: - Private View Components
        
    /// A computed property for the checkbox icon, which visually represents the `isChecked` state.
    private var checkboxIcon: some View {
        Image(systemName: isChecked ? "checkmark.square.fill" : "square")
            .font(.title3)
            .fontWeight(.semibold)
            .foregroundStyle(isChecked ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            // A minor vertical adjustment for better visual alignment with the text.
            .padding(.top, 2)
            .frame(width: 24, alignment: .center)
    }
        
    /// A computed property that applies final styling to the input `AttributedString`.
    private var finalStyledText: AttributedString {
        var newAttributedString = self.text
        let fullRange = newAttributedString.startIndex..<newAttributedString.endIndex
        
        // Apply base styles for font and text color. The text color fades if the
        // checkbox is visible and unchecked to provide a visual cue.
        newAttributedString[fullRange].font = .body
        newAttributedString[fullRange].foregroundColor = showCheckbox
            ? (isChecked ? .primary : .secondary)
            : .primary
        
        // Iterate through the runs of the attributed string to ensure any embedded links
        // retain their distinct accent color and underline, overriding the base color.
        newAttributedString.runs.forEach { run in
            if run.link != nil {
                newAttributedString[run.range].foregroundColor = .accentColor
                newAttributedString[run.range].underlineStyle = .single
            }
        }
        return newAttributedString
    }
}
