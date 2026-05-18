import Foundation

/// Optional metadata that can be attached to a clickwrap acceptance submission.
///
/// Pass an instance of this struct to `SpotDraftManager.submitAcceptance(userIdentifier:metadata:)`
/// to enrich the consent record stored on the SpotDraft backend.  All fields are optional —
/// supply only what is available in your application context.
///
/// ## Example
/// ```swift
/// let metadata = ClickwrapSubmitMetadata(
///     firstName: "Jane",
///     lastName: "Doe",
///     userEmail: "jane@example.com",
///     additionalCustomInformation: ["plan": "enterprise"],
///     keyPointerInformation: ["contractRef": "MSA-2024"],
///     externalMetadata: ["crmId": "SF-00001"]
/// )
/// SpotDraftManager.submitAcceptance(userIdentifier: userId, metadata: metadata)
/// ```
public struct ClickwrapSubmitMetadata {
    /// The user's first name.
    public let firstName: String?

    /// The user's last name.
    public let lastName: String?

    /// The user's email address.
    public let userEmail: String?

    /// Arbitrary key–value pairs to attach as custom information on the consent record.
    /// Values must be JSON-serialisable types (`String`, `Int`, `Double`, `Bool`, `[Any]`, `[String: Any]`).
    public let additionalCustomInformation: [String: Any]?

    /// Structured metadata used to populate contract field pointers on the consent record.
    /// Values must be JSON-serialisable types.
    public let keyPointerInformation: [String: Any]?

    /// External-system context to store alongside the consent record (e.g. CRM IDs, order references).
    /// Values must be JSON-serialisable types.
    public let externalMetadata: [String: Any]?

    /// Creates a new `ClickwrapSubmitMetadata` instance.
    ///
    /// - Parameters:
    ///   - firstName: The user's first name. Defaults to `nil`.
    ///   - lastName: The user's last name. Defaults to `nil`.
    ///   - userEmail: The user's email address. Defaults to `nil`.
    ///   - additionalCustomInformation: Arbitrary custom key–value pairs. Defaults to `nil`.
    ///   - keyPointerInformation: Contract-field pointer metadata. Defaults to `nil`.
    ///   - externalMetadata: External system context data. Defaults to `nil`.
    public init(
        firstName: String? = nil,
        lastName: String? = nil,
        userEmail: String? = nil,
        additionalCustomInformation: [String: Any]? = nil,
        keyPointerInformation: [String: Any]? = nil,
        externalMetadata: [String: Any]? = nil
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.userEmail = userEmail
        self.additionalCustomInformation = additionalCustomInformation
        self.keyPointerInformation = keyPointerInformation
        self.externalMetadata = externalMetadata
    }
}
