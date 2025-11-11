
import Foundation

/// Data class representing the response from the consent status check API.
///
/// This model encapsulates the user's current consent status for a given clickwrap
/// and indicates whether a re-acceptance flow needs to be triggered.
public struct ConsentStatusResponse: Codable {
    /// The overall consent status of the user, indicating if policies are accepted, pending, etc.
    public let consentStatus: ConsentStatus
    /// A boolean flag indicating whether the user needs to go through
    /// the acceptance flow again (e.g., due to updated policies).
    public let triggerAcceptance: Bool

    enum CodingKeys: String, CodingKey {
        case consentStatus = "status"
        case triggerAcceptance = "trigger_acceptance"
    }
}
