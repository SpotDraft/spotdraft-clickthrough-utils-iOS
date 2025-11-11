import Foundation

/// A data model representing a single legal policy that a user must interact with
/// as part of a clickwrap. Each policy is typically associated with an underlying `Agreement`.
///
/// This class contains the unique identifier for the policy, the rich text to be displayed
/// to the user, an associated version ID, and a mutable flag indicating whether the policy
/// has been accepted by the user.
public struct Policy: Codable, Identifiable {
    /// The unique integer ID of the policy.
    public let id: Int
    /// The rich text content of the policy to be displayed to the user.
    /// This can be a raw HTML string or a `NSAttributedString` if pre-processed for attributed text rendering.
    public let content: String
    /// A list of integer IDs of the agreements associated with this policy.
    public let agreementIds: [Int]
    /// An optional unique identifier for the specific version of the agreement
    /// this policy represents. Used primarily for backend tracking.
    public let versionId: Int?
    /// A mutable flag indicating whether the user has accepted this specific policy.
    /// This state changes based on user interaction (e.g., checking a checkbox).
    /// Defaults to `false` upon initial loading.
    public var isAccepted: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case content
        case agreementIds = "agreement_ids" // Corrected mapping
        case versionId
        case isAccepted
    }

    /// Initializes a new `Policy` instance.
    /// - Parameters:
    ///   - id: The unique identifier for the policy.
    ///   - content: The displayable content of the policy.
    ///   - agreementIds: An array of IDs of associated agreements.
    ///   - versionId: An optional version identifier for the policy.
    ///   - isAccepted: A boolean indicating whether the policy is accepted.
    public init(id: Int, content: String, agreementIds: [Int], versionId: Int?, isAccepted: Bool) {
        self.id = id
        self.content = content
        self.agreementIds = agreementIds
        self.versionId = versionId
        self.isAccepted = isAccepted
    }

    /// Creates a new `Policy` instance with updated properties, maintaining immutability.
    /// - Parameters:
    ///   - id: Optional new ID. If `nil`, the current ID is used.
    ///   - content: Optional new content. If `nil`, the current content is used.
    ///   - agreementIds: Optional new array of agreement IDs. If `nil`, the current agreement IDs are used.
    ///   - versionId: Optional new version ID. If `nil`, the current version ID is used.
    ///   - isAccepted: Optional new acceptance status. If `nil`, the current acceptance status is used.
    /// - Returns: A new `Policy` instance with the specified changes.
    func copy(id: Int? = nil, content: String? = nil, agreementIds: [Int]? = nil, versionId: Int? = nil, isAccepted: Bool? = nil) -> Policy {
        return Policy(
            id: id ?? self.id,
            content: content ?? self.content,
            agreementIds: agreementIds ?? self.agreementIds,
            versionId: versionId ?? self.versionId,
            isAccepted: isAccepted ?? self.isAccepted
        )
    }
}