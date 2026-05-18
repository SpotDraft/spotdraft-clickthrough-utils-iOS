
import Foundation

/// Represents the complete request body structure for submitting clickwrap acceptance.
/// This model is serialized into JSON and sent to the `/execute` API endpoint.
///
/// All fields except `userIdentifier` and `agreements` are optional.  The optional
/// metadata fields (`firstName`, `lastName`, `userEmail`, `additionalCustomInformation`,
/// `keyPointerInformation`, `externalMetadata`) are omitted from the JSON payload when
/// `nil`, keeping the wire format backward-compatible.
public struct SubmissionRequestModel: Encodable {
    /// A unique string identifying the user performing the acceptance.
    let userIdentifier: String
    /// The public ID (UUID) of the clickwrap configuration being executed.
    let clickwrapPublicId: String?
    /// A list of `AgreementBody` objects, each detailing an agreement's acceptance status.
    let agreements: [AgreementBody]

    // MARK: - Optional metadata fields (Gap 1 fix)

    /// The user's first name.
    let firstName: String?
    /// The user's last name.
    let lastName: String?
    /// The user's email address.
    let userEmail: String?
    /// Arbitrary key–value pairs to store as custom information on the consent record.
    let additionalCustomInformation: [String: AnyCodable]?
    /// Structured contract-field pointer metadata.
    let keyPointerInformation: [String: AnyCodable]?
    /// External-system context data to store alongside the consent record.
    let externalMetadata: [String: AnyCodable]?

    enum CodingKeys: String, CodingKey {
        case userIdentifier = "user_identifier"
        case clickwrapPublicId = "clickwrap_public_id"
        case agreements = "agreements"
        case firstName = "first_name"
        case lastName = "last_name"
        case userEmail = "user_email"
        case additionalCustomInformation = "additional_custom_information"
        case keyPointerInformation = "key_pointer_information"
        case externalMetadata = "external_metadata"
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(userIdentifier, forKey: .userIdentifier)
        try container.encodeIfPresent(clickwrapPublicId, forKey: .clickwrapPublicId)
        try container.encode(agreements, forKey: .agreements)
        try container.encodeIfPresent(firstName, forKey: .firstName)
        try container.encodeIfPresent(lastName, forKey: .lastName)
        try container.encodeIfPresent(userEmail, forKey: .userEmail)
        try container.encodeIfPresent(additionalCustomInformation, forKey: .additionalCustomInformation)
        try container.encodeIfPresent(keyPointerInformation, forKey: .keyPointerInformation)
        try container.encodeIfPresent(externalMetadata, forKey: .externalMetadata)
    }
}

/// Represents the structure for a single agreement's data within the `RequestBody`.
/// This is used when submitting acceptance information to the API.
public struct AgreementBody: Codable {
    /// The unique identifier of the agreement.
    let id: Int
    /// The specific version ID of the agreement that the user is accepting.
    let versionId: Int
    /// A boolean indicating whether the user has "clicked" (accepted/viewed) this agreement.
    let hasClicked: Bool

    enum CodingKeys: String, CodingKey {
        case id = "id"
        case versionId = "version_id"
        case hasClicked = "has_clicked"
    }
}
