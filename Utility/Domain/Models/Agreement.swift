import Foundation

/**
 A model representing a core legal agreement.
 
 This struct holds the essential details of an agreement, such as its title and URL,
 and tracks whether the user has viewed the full document for compliance purposes.
 */
public struct Agreement: Identifiable, Hashable, Equatable {
    /// The unique identifier for the agreement.
    public let id: Int
    
    /// The official title of the agreement.
    public let title: String
    
    /// The public URL where the full legal document can be viewed.
    public let publicUrl: String?
    
    /// A Boolean value that becomes `true` when the user taps the hyperlink to this agreement.
    public var isViewed: Bool = false
}
