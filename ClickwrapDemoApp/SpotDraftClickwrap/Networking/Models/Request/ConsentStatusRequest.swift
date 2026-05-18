import Foundation

/// Request body for `POST .../consent_status/`.
///
/// The backend only consumes `user_identifier`; the previous iteration of this model
/// included `additional_custom_information`, `key_pointer_information`, and `agreements`
/// which the API ignores entirely.  Those fields have been removed to keep the wire
/// format accurate and the model self-documenting.
public struct ConsentStatusRequest: Encodable {
    /// A unique identifier for the user whose consent status is being checked.
    let userIdentifier: String

    enum CodingKeys: String, CodingKey {
        case userIdentifier = "user_identifier"
    }
}
