import Foundation
import SwiftUI

/**
 An internal utility that provides stateless helper functions for parsing and formatting HTML content.
 
 This enum encapsulates the logic for converting raw HTML strings from the API into structured data
 and rich text `AttributedString` objects suitable for display in a SwiftUI application.
 */
internal enum TextFormatter {
    
    /**
     Parses an HTML string to find all anchor (`<a>`) tags that contain a `data-agreement-id` attribute.
     
     This function is crucial for linking the user-facing HTML text to the underlying `Agreement` models.
     It uses regular expressions to extract the agreement ID, the `href` (URL), and the link's inner text (title).
     
     - Parameter html: The raw HTML string to parse.
     - Returns: An array of tuples, where each tuple contains the `id`, `url`, and `title` for a found link.
       Returns an empty array if no matching links are found or if an error occurs.
     */
    static func extractLinks(from html: String) -> [(id: Int, url: String?, title: String?)] {
        var results: [(id: Int, url: String?, title: String?)] = []
        let pattern = #"<a[^>]*data-agreement-id\s*=\s*["']?(\d+)["']?[^>]*href=["']([^"']+)["'][^>]*>(.*?)</a>"#
        
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            Logger.shared.log(level: .error, "Failed to create regex for link extraction.")
            return []
        }

        let nsRange = NSRange(html.startIndex..<html.endIndex, in: html)
        regex.matches(in: html, options: [], range: nsRange).forEach { match in
            if let idRange = Range(match.range(at: 1), in: html),
               let urlRange = Range(match.range(at: 2), in: html),
               let titleRange = Range(match.range(at: 3), in: html),
               let id = Int(html[idRange])
            {
                let url = String(html[urlRange])
                let title = String(html[titleRange])
                results.append((id: id, url: url, title: title))
            }
        }
        return results
    }
    
    /**
     Converts a raw HTML string into a SwiftUI `AttributedString`.
     
     This is the core function for rendering rich text. It leverages system frameworks to transform
     an HTML string into a fully formatted `AttributedString`, which preserves hyperlinks, bolding,
     and other styles for display in a SwiftUI `Text` view.
     
     - Parameter htmlString: The HTML string to convert.
     - Returns: An optional `AttributedString`. Returns `nil` if the input string is `nil` or if the
       conversion fails.
     */
    static func createAttributedStringFromHTML(htmlString: String?) -> AttributedString? {
        guard let html = htmlString,
              let data = html.data(using: .utf8),
              let nsAttributedString = try? NSAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue],
                documentAttributes: nil
              )
        else {
            return nil
        }
        
        return AttributedString(nsAttributedString)
    }

    /**
     Extracts only the plain text content from an HTML string, stripping all HTML tags.
     
     This function is useful for obtaining a clean, unformatted string, for example, to set a
     `displayTitle` property on a `Policy` or for use in accessibility labels where formatting is not needed.
     
     - Parameter htmlString: The HTML string from which to extract plain text.
     - Returns: A `String` containing only the text content, with leading/trailing whitespace trimmed.
       Returns an empty string if the input cannot be parsed.
     */
    static func extractPolicyTitle(from htmlString: String) -> String {
        guard let data = htmlString.data(using: .utf8),
              let attributedString = try? NSAttributedString(
                data: data,
                options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue],
                documentAttributes: nil
              )
        else {
            return ""
        }
        
        return attributedString.string.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
