import SwiftUI
import UIKit

// MARK: - PolicyRow
/// A SwiftUI view that displays a single policy with an optional checkbox and tappable agreement links.
/// It combines a checkbox (for user consent) with an `AttributedText` view that renders HTML content
/// and highlights specific agreements as interactive links.
struct PolicyRow: View {
    /// Indicates whether the policy's checkbox is currently checked.
    var isChecked: Bool
    /// The policy object containing content and metadata.
    let policy: Policy
    /// A list of agreements associated with the policy, used to create tappable links within the content.
    let agreements: [Agreement]
    /// The display type of the policy row, which can affect the visibility of the checkbox.
    let displayType: DisplayType
    /// A closure to be called when the checkbox is toggled.
    let onToggle: () -> Void
    /// A closure to be called when an agreement link within the text is clicked.
    /// Parameters: (agreementId: Int, publicUrl: String)
    let onAgreementClick: (Int, String) -> Void

    /// State variable to hold the dynamically calculated height of the `AttributedText` view.
    @State private var height: CGFloat = .zero

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            // Display the checkbox only if the display type is not .inline
            if displayType != .inline {
                Button(action: onToggle) {
                    Image(systemName: isChecked ? "checkmark.square.fill" : "square")
                        .font(.system(size: 20))
                        .foregroundColor(isChecked ? .accentColor : .secondary)
                }
                .padding(.top, 3) // Adjust padding to align with text
            }

            // AttributedText view to render HTML content with tappable links
            AttributedText(
                htmlString: policy.content,
                agreements: agreements,
                onAgreementClick: onAgreementClick,
                dynamicHeight: $height
            )
            // Ensure the text view takes available width and uses the dynamic height
            .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
            // Reduce opacity if the policy is not checked and not inline, to visually indicate it's not fully active
            .opacity(displayType != .inline && !isChecked ? 0.7 : 1)
        }
    }
}


// MARK: - AttributedText
/// A `UIViewRepresentable` that wraps a `UITextView` to display HTML content
/// and make specific agreement titles tappable links. It also dynamically adjusts its height.
struct AttributedText: UIViewRepresentable {
    /// The HTML string content to be displayed.
    let htmlString: String
    /// An array of `Agreement` objects, used to identify and create links for agreement titles within the HTML.
    let agreements: [Agreement]
    /// A closure called when an agreement link is tapped.
    let onAgreementClick: (Int, String) -> Void
    /// A binding to a CGFloat that will be updated with the intrinsic height of the `UITextView`.
    @Binding var dynamicHeight: CGFloat

    /// Creates the coordinator object that acts as the `UITextViewDelegate`.
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    /// Creates and configures the `FixedTextView` (a subclass of `UITextView`).
    func makeUIView(context: Context) -> FixedTextView {
        let tv = FixedTextView()
        tv.delegate = context.coordinator
        tv.backgroundColor = .clear
        tv.isScrollEnabled = false
        tv.isEditable = false
        // isSelectable must be true for links to be tappable.
        // Unwanted selection behavior is mitigated by disabling the long-press gesture in `FixedTextView`.
        tv.isSelectable = true
        tv.isUserInteractionEnabled = true // Ensure user interaction is enabled for links

        // Remove default padding for precise layout
        tv.textContainerInset = .zero
        tv.textContainer.lineFragmentPadding = 0
        tv.textContainer.lineBreakMode = .byWordWrapping
        tv.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        // Define the appearance of tappable links
        tv.linkTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]

        return tv
    }

    /// Updates the `UITextView` with new data from SwiftUI.
    func updateUIView(_ uiView: FixedTextView, context: Context) {
        // Build the attributed string from HTML and agreement data
        let attr = buildAttributed()
        uiView.attributedText = attr

        // Asynchronously update the height after layout to avoid SwiftUI layout warnings
        DispatchQueue.main.async {
            uiView.setNeedsLayout()
            uiView.layoutIfNeeded()

            // Set text container size to calculate intrinsic height
            uiView.textContainer.size = CGSize(
                width: uiView.bounds.width,
                height: .greatestFiniteMagnitude
            )
            uiView.layoutManager.ensureLayout(for: uiView.textContainer)

            // Calculate the actual height needed for the content
            let size = uiView.sizeThatFits(
                CGSize(width: uiView.bounds.width, height: .greatestFiniteMagnitude)
            )

            // Update the binding if the height has changed
            if dynamicHeight != size.height {
                dynamicHeight = size.height
            }
        }
    }

    // MARK: - Build attributed
    /// Converts the HTML string into an `NSAttributedString` and embeds tappable links for agreements.
    private func buildAttributed() -> NSAttributedString {
        // Wrap HTML content with a basic style to ensure consistent font and color
        let html = """
        <style>
        body {
            font-family: -apple-system;
            color: #000000;
            word-wrap: break-word;
        }
        </style>
        \(htmlString)
        """

        // Convert HTML string to NSAttributedString
        guard let data = html.data(using: String.Encoding.utf8),
              let attr = try? NSMutableAttributedString(
                    data: data,
                    options: [.documentType: NSAttributedString.DocumentType.html],
                    documentAttributes: nil) else {
            // Fallback to plain string if HTML conversion fails
            return NSAttributedString(string: htmlString)
        }

        // Apply consistent font size and paragraph styling
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 4 // Add line spacing for better readability

        attr.beginEditing()
        attr.enumerateAttributes(in: NSRange(location: 0, length: attr.length)) { attrs, range, _ in
            var new = attrs

            // Adjust font size
            if let f = new[.font] as? UIFont {
                new[.font] = f.withSize(16) // Set a consistent font size
            }

            new[.paragraphStyle] = paragraph
            attr.setAttributes(new, range: range)
        }

        // Add agreement links by searching for agreement titles in the attributed string
        let full = attr.string // Get the plain string representation for searching

        for a in agreements {
            guard a.publicUrl != nil else { continue }

            // Use a regular expression with word boundaries (\b) to match the exact agreement title.
            // This prevents incorrectly matching a title that is a substring of another (e.g., "testing" in "testing98").
            let pattern = "\\b\(NSRegularExpression.escapedPattern(for: a.title))\\b"
            
            do {
                let regex = try NSRegularExpression(pattern: pattern, options: .caseInsensitive)
                let matches = regex.matches(in: full, options: [], range: NSRange(location: 0, length: full.utf16.count))

                for match in matches {
                    // Embed a custom URL scheme ("agreement://") with the agreement ID
                    attr.addAttribute(
                        NSAttributedString.Key.link,
                        value: "agreement://\(a.id)",
                        range: match.range
                    )
                }
            } catch {
                // Log the error if regex fails, though it's unlikely with the escaped pattern.
                print("Regex error for pattern \(pattern): \(error.localizedDescription)")
            }
        }

        attr.endEditing()
        return attr
    }

    // MARK: Coordinator
    /// A coordinator class to act as the `UITextViewDelegate` for `AttributedText`.
    class Coordinator: NSObject, UITextViewDelegate {
        let parent: AttributedText

        init(_ parent: AttributedText) {
            self.parent = parent
        }

        /// Handles interactions with URLs in the `UITextView`.
        func textView(_ textView: UITextView,
                      shouldInteractWith url: URL,
                      in range: NSRange) -> Bool {
            // Check if the tapped URL uses our custom "agreement" scheme
            if url.scheme == "agreement",
               let id = Int(url.host ?? ""), // Extract agreement ID from the host
               let match = parent.agreements.first(where: { $0.id == id }), // Find the matching agreement
               let link = match.publicUrl { // Ensure it has a public URL

                // Call the onAgreementClick closure defined in the SwiftUI view
                parent.onAgreementClick(id, link)
                return false // Indicate that the UITextView should not handle the URL itself
            }

            // For any other URL (e.g., http/https), let the UITextView handle it (e.g., open in Safari)
            return true
        }
    }
}


// MARK: - FixedTextView
/// A custom subclass of `UITextView` designed to work within SwiftUI's `UIViewRepresentable`.
/// It disables unwanted `UITextView` behaviors like scrolling, editing, and long-press gestures,
/// and ensures proper layout for dynamic height calculation.
class FixedTextView: UITextView {

    /// Overrides `layoutSubviews` to ensure the text container's size is correctly set
    /// for accurate content layout and height calculation.
    override func layoutSubviews() {
        super.layoutSubviews()

        // Set text container width to bounds width and height to a very large value
        // to allow content to determine its natural height.
        textContainer.size = CGSize(
            width: bounds.width,
            height: .greatestFiniteMagnitude
        )

        // Force layout manager to ensure all text is laid out.
        layoutManager.ensureLayout(for: textContainer)
    }

    /// Prevents the `UITextView` from becoming the first responder, which would
    /// typically bring up the keyboard or selection menu.
    override var canBecomeFirstResponder: Bool { false }

    /// Overrides `addGestureRecognizer` to disable specific unwanted gestures.
    /// Currently, it disables `UILongPressGestureRecognizer` to prevent text selection
    /// and the associated context menu.
    override func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
        // Disable UILongPressGestureRecognizer to prevent text selection and context menu
        if gestureRecognizer is UILongPressGestureRecognizer {
            gestureRecognizer.isEnabled = false
        }
        super.addGestureRecognizer(gestureRecognizer)
    }
}
