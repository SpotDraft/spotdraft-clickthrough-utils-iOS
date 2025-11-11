import Foundation

/// A data model representing a core legal agreement that is part of a clickwrap.
///
/// This class holds the essential details of a single agreement, such as its unique identifier,
/// its display title, a public URL where the full text can be viewed, and a flag to track
/// whether the user has viewed the document.
public struct Agreement: Codable {
    /// The unique integer ID of the agreement. This ID is used to link to policy acceptance states.
    public let id: Int
    /// The plain-text display title of the agreement (e.g., "Terms of Service").
    /// This is usually derived from the agreement version name or HTML content.
    public let title: String
    /// An optional URL where the full text of the agreement can be accessed publicly.
    /// If `nil`, the agreement might be embedded or not directly viewable via a URL.
    public let publicUrl: String?
    /// An optional unique identifier for the specific version of the agreement.
    public let versionId: Int?
    /// A mutable flag indicating whether the user has viewed the full agreement document.
    /// This is typically set to `true` when the user interacts with a "View" link or button.
    /// Defaults to `false` upon initial loading.
    public var isViewed: Bool

    /// Initializes a new `Agreement` instance.
    /// - Parameters:
    ///   - id: The unique identifier for the agreement.
    ///   - title: The human-readable title of the agreement.
    ///   - publicUrl: An optional URL where the full text of the agreement can be viewed.
    ///   - versionId: An optional version identifier for the agreement.
    ///   - isViewed: A boolean indicating whether the user has viewed this agreement.
    public init(id: Int, title: String, publicUrl: String?, versionId: Int?, isViewed: Bool) {
        self.id = id
        self.title = title
        self.publicUrl = publicUrl
        self.versionId = versionId
        self.isViewed = isViewed
    }

    /// Creates a new `Agreement` instance with updated properties, maintaining immutability.
    /// - Parameters:
    ///   - id: Optional new ID. If `nil`, the current ID is used.
    ///   - title: Optional new title. If `nil`, the current title is used.
    ///   - publicUrl: Optional new public URL. If `nil`, the current public URL is used.
    ///   - versionId: Optional new version ID. If `nil`, the current version ID is used.
    ///   - isViewed: Optional new viewed status. If `nil`, the current viewed status is used.
    /// - Returns: A new `Agreement` instance with the specified changes.
    func copy(id: Int? = nil, title: String? = nil, publicUrl: String? = nil, versionId: Int? = nil, isViewed: Bool? = nil) -> Agreement {
        return Agreement(
            id: id ?? self.id,
            title: title ?? self.title,
            publicUrl: publicUrl ?? self.publicUrl,
            versionId: versionId ?? self.versionId,
            isViewed: isViewed ?? self.isViewed
        )
    }
}
