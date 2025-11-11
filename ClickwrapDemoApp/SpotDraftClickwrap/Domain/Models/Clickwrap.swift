import Foundation

/// Represents the core domain model for a clickwrap configuration.
///
/// This data class aggregates all the necessary information for rendering and managing
/// a clickwrap interaction, including the list of policies, associated legal agreements,
/// the public ID of the clickwrap, and its display type.
public struct Clickwrap: Codable {
    /// A list of [Policy] objects that the user must review and accept.
    public let policies: [Policy]
    /// A list of [Agreement] objects, which are the detailed legal documents
    /// linked from the policies.
    public let agreements: [Agreement]
    /// The unique public identifier (UUID) for this clickwrap configuration.
    public let publicId: String?
    /// The [DisplayType] enum, indicating how the clickwrap should be rendered
    /// (e.g., with a single checkbox for all policies, or multiple individual checkboxes).
    public let displayType: DisplayType

    /// Initializes a new `Clickwrap` instance.
    /// - Parameters:
    ///   - policies: A list of `Policy` objects.
    ///   - agreements: A list of `Agreement` objects.
    ///   - publicId: The public identifier for the clickwrap.
    ///   - displayType: The display type of the clickwrap.
    public init(policies: [Policy], agreements: [Agreement], publicId: String?, displayType: DisplayType) {
        self.policies = policies
        self.agreements = agreements
        self.publicId = publicId
        self.displayType = displayType
    }

    /// Creates a new `Clickwrap` instance with updated properties, maintaining immutability.
    /// - Parameters:
    ///   - policies: Optional new list of policies. If `nil`, the current policies are used.
    ///   - agreements: Optional new list of agreements. If `nil`, the current agreements are used.
    ///   - publicId: Optional new public ID. If `nil`, the current public ID is used.
    ///   - displayType: Optional new display type. If `nil`, the current display type is used.
    /// - Returns: A new `Clickwrap` instance with the specified changes.
    func copy(policies: [Policy]? = nil, agreements: [Agreement]? = nil, publicId: String? = nil, displayType: DisplayType? = nil) -> Clickwrap {
        return Clickwrap(
            policies: policies ?? self.policies,
            agreements: agreements ?? self.agreements,
            publicId: publicId ?? self.publicId,
            displayType: displayType ?? self.displayType
        )
    }
}