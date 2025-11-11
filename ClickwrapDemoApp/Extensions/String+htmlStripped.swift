import Foundation

// MARK: - String Extension

/// This file extends the `String` class with a utility for stripping HTML tags.
/// It provides a convenient way to remove all HTML markup from a string, leaving only the plain text content.
extension String {
    
    /// A computed property that returns a new string with all HTML tags removed.
    ///
    /// This property uses a regular expression to find and remove any sequence of characters
    /// that starts with `<` and ends with `>`, which is the standard format for HTML tags.
    ///
    /// - Note: For very large strings or high-performance requirements, creating a single
    ///   `NSRegularExpression` instance and reusing it might be more efficient.
    ///
    /// - Returns: A new string with all HTML tags removed.
    var htmlStripped: String {
        do {
            // The regular expression pattern to match HTML tags.
            let regex = try NSRegularExpression(pattern: "<[^>]+>", options: .caseInsensitive)
            
            // Perform the replacement on the entire range of the string.
            return regex.stringByReplacingMatches(in: self, options: [], range: NSRange(location: 0, length: self.utf16.count), withTemplate: "")
        } catch {
            // If the regex is invalid, log the error and return the original string.
            print("Error creating regex for HTML stripping: \(error.localizedDescription)")
            return self
        }
    }
}