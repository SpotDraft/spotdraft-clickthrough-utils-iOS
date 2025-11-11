
import Foundation

/// Represents the complete request body structure for submitting clickwrap acceptance.
/// This model is serialized into JSON and sent to the `/execute` API endpoint.
public struct SubmissionRequestModel: Codable {
    /// A unique string identifying the user performing the acceptance.
    let userIdentifier: String
    /// The public ID (UUID) of the clickwrap configuration being executed.
    let clickwrapPublicId: String?
    /// A list of `AgreementBody` objects, each detailing an agreement's acceptance status.
    let agreements: [AgreementBody]

    enum CodingKeys: String, CodingKey {
        case userIdentifier = "user_identifier"
        case clickwrapPublicId = "clickwrap_public_id"
        case agreements = "agreements"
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
