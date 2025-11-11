import SwiftUI
import UIKit

// MARK: - UIColor Extension

/// This extension provides a utility to convert a `UIColor` to a hexadecimal string representation.
/// It is used to ensure that the text color in the `AttributedText` view matches the system's
/// label color, which is essential for supporting both light and dark modes.
///
/// Note: This extension could be moved to a dedicated `Extensions` directory for better
/// project organization.
extension UIColor {
    /// Converts the `UIColor` to a hexadecimal string.
    /// - Returns: A hexadecimal string representation of the color, or `nil` if the color components cannot be retrieved.
    func toHex() -> String? {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else {
            return nil
        }
        
        let rgb = (Int)(red * 255) << 16 | (Int)(green * 255) << 8 | (Int)(blue * 255)
        return String(format: "#%06x", rgb)
    }
}

// MARK: - PolicyRow

/// A view that displays a single policy, including a checkbox for consent and a text view
/// for the policy content. The content is rendered as an attributed string, allowing for
// rich text formatting and embedded links.
struct PolicyRow: View {
    // MARK: - Properties
    
    var isChecked: Bool
    let policy: Policy
    let agreements: [Agreement]
    let displayType: DisplayType
    let onToggle: () -> Void
    let onAgreementClick: (Int, String) -> Void
    
    @State private var textHeight: CGFloat = 0
    
    // MARK: - Body
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if displayType != .inline {
                // Checkbox for toggling consent
                Button(action: onToggle) {
                    Image(systemName: isChecked ? Strings.checkmarkSquareFill : Strings.square)
                        .font(.system(size: 20))
                        .foregroundColor(isChecked ? .accentColor : .secondary)
                }
                .padding(.top, 2)
            }
            
            // Attributed text for the policy content
            AttributedText(
                htmlString: policy.content,
                agreements: agreements,
                onAgreementClick: onAgreementClick,
                height: $textHeight
            )
            .frame(maxWidth: .infinity, minHeight: textHeight, alignment: .leading)
            .opacity(displayType != .inline && !isChecked ? 0.7 : 1.0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - AttributedText

/// A `UIViewRepresentable` that wraps a `UITextView` to display an HTML string with
/// embedded links. It handles link interactions and dynamically adjusts its height based on the content.
struct AttributedText: UIViewRepresentable {
    // MARK: - Properties
    
    let htmlString: String
    let agreements: [Agreement]
    let onAgreementClick: (Int, String) -> Void
    @Binding var height: CGFloat
    
    // MARK: - UIViewRepresentable
    
    func makeUIView(context: Context) -> LinkHandlingTextView {
        let textView = LinkHandlingTextView()
        textView.isEditable = false
        textView.isScrollEnabled = false
        textView.backgroundColor = .clear
        textView.delegate = context.coordinator
        textView.textContainerInset = .zero
        textView.textDragInteraction?.isEnabled = false
        textView.dataDetectorTypes = []
        textView.textContainer.lineFragmentPadding = 0
        textView.textContainer.maximumNumberOfLines = 0
        textView.textContainer.lineBreakMode = .byWordWrapping
        textView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        
        textView.linkTextAttributes = [
            .foregroundColor: UIColor.systemBlue,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        
        return textView
    }
    
    func updateUIView(_ uiView: LinkHandlingTextView, context: Context) {
        Task {
            let attributedString = await makeAttributedString()
            await MainActor.run {
                uiView.attributedText = attributedString
                
                // Adjust the height of the view to fit the content
                let size = uiView.sizeThatFits(CGSize(width: uiView.bounds.width, height: .greatestFiniteMagnitude))
                if height != size.height {
                    height = size.height
                }
            }
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    // MARK: - Attributed String Generation
    
    /// Creates an `NSAttributedString` from the HTML string, applying styles and embedding links.
    private func makeAttributedString() async -> NSAttributedString {
        var processedHtmlString = htmlString
        
        // Replace common double arrow HTML entities and Unicode characters with a single right arrow
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "&raquo;", with: "&rarr;")
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "&#x21D2;", with: "&rarr;")
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "&#8658;", with: "&rarr;")
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "»", with: "→")
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "⇒", with: "→")
        processedHtmlString = processedHtmlString.replacingOccurrences(of: "≫", with: "→")
        
        let styledHtml = """
        <style>
            body {
                \(Strings.fontFamilySystem)
                color: \(UIColor.label.toHex() ?? Strings.defaultHexColor);
                word-wrap: break-word;
                white-space: normal;
            }
        </style>
        \(processedHtmlString)
        """
        
        guard let data = styledHtml.data(using: .utf8),
              let attributedString = try? NSMutableAttributedString(
                  data: data,
                  options: [.documentType: NSAttributedString.DocumentType.html],
                  documentAttributes: nil
              ) else {
            return NSAttributedString(string: htmlString)
        }
        
        // Apply paragraph style and font size
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 5
        
        attributedString.enumerateAttributes(in: NSRange(location: 0, length: attributedString.length)) { attributes, range, _ in
            var newAttributes = attributes
            if let font = attributes[.font] as? UIFont {
                newAttributes[.font] = font.withSize(18)
            }
            newAttributes[.paragraphStyle] = paragraphStyle
            attributedString.setAttributes(newAttributes, range: range)
        }
        
        // Sort agreements by title length in descending order to match longer titles first
        let sortedAgreements = agreements.sorted { $0.title.count > $1.title.count }
        
        // Embed links for agreements
        let fullText = attributedString.string
        for agreement in sortedAgreements {
            if let _ = agreement.publicUrl {
                var searchRange = fullText.startIndex..<fullText.endIndex
                while let range = fullText.range(of: agreement.title, options: .caseInsensitive, range: searchRange) {
                    let nsRange = NSRange(range, in: fullText)
                    attributedString.addAttribute(.link, value: "\(Strings.agreementScheme)\(agreement.id)", range: nsRange)
                    searchRange = range.upperBound..<fullText.endIndex
                }
            }
        }
        
        return attributedString
    }
    
    // MARK: - Coordinator
    
    /// The coordinator for the `AttributedText` view, responsible for handling `UITextViewDelegate` callbacks.
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: AttributedText
        
        init(_ parent: AttributedText) {
            self.parent = parent
        }
        
        /// Handles interactions with URLs in the text view.
        func textView(_ textView: UITextView, shouldInteractWith url: URL, in characterRange: NSRange) -> Bool {
            textView.selectedTextRange = nil
            
            // Handle custom agreement links
            if url.scheme == "agreement", let host = url.host, let agreementId = Int(host) {
                if let agreement = parent.agreements.first(where: { $0.id == agreementId }),
                   let link = agreement.publicUrl {
                    parent.onAgreementClick(agreementId, link)
                }
                return false
            }
            
            // Allow default handling for other URLs
            return true
        }
    }
    
    // MARK: - LinkHandlingTextView
    
    /// A custom `UITextView` subclass that disables long-press gestures to prevent the
    /// text selection menu from appearing.
    class LinkHandlingTextView: UITextView {
        override var canBecomeFirstResponder: Bool {
            false
        }
        
        override func addGestureRecognizer(_ gestureRecognizer: UIGestureRecognizer) {
            // Disable long-press gestures
            if gestureRecognizer is UILongPressGestureRecognizer {
                gestureRecognizer.isEnabled = false
            }
            super.addGestureRecognizer(gestureRecognizer)
        }
    }
}