
import Foundation

/// Represents the consent status returned by the backend API.
public enum ConsentStatus: String, Codable {
    /// Indicates that the user has not yet accepted the policies.
    case notAccepted = "NOT_ACCEPTED"
    /// Indicates that the user has accepted an older version of the policies.
    case acceptedOlderVersion = "ACCEPTED_OLDER_VERSION"
    /// Indicates that the user has accepted the latest version of the policies.
    case acceptedLatestVersion = "ACCEPTED_LATEST_VERSION"
}
