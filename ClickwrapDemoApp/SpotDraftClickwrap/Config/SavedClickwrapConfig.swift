import Foundation

/// A structure representing a saved configuration for a Clickwrap agreement.
/// This model is used to store and retrieve Clickwrap configurations locally,
/// allowing the application to manage multiple Clickwrap instances.
///
/// Conforms to:
/// - `Codable`: Enables easy encoding to and decoding from data formats (e.g., JSON, Plist) for persistence.
/// - `Hashable`: Allows instances to be used in sets or as dictionary keys, useful for uniqueness checks.
/// - `Identifiable`: Provides a stable `id` property, making it suitable for use in SwiftUI lists and other views
///   that require unique identification of elements.
struct SavedClickwrapConfig: Codable, Hashable, Identifiable {
    /// A unique identifier for the saved Clickwrap configuration.
    /// Derived from `clickwrapId` to satisfy the `Identifiable` protocol.
    var id: String { clickwrapId }
    
    /// A user-friendly name for this Clickwrap configuration, often used for display purposes.
    var name: String
    
    /// The unique identifier of the Clickwrap agreement as provided by the backend service.
    var clickwrapId: String
    
    /// The domain associated with the Clickwrap service.
    /// This typically specifies the tenant or organization for which the Clickwrap is configured.
    var domain: String
    
    /// The base URL of the Clickwrap service API endpoint.
    /// This is crucial for constructing network requests to fetch and submit Clickwrap data.
    var baseURL: String
    
    /// The specific cluster or environment where the Clickwrap service is hosted.
    /// This helps in routing requests to the correct backend infrastructure.
    var cluster: String

    /// Defines the coding keys to map properties to their corresponding JSON keys during encoding and decoding.
    /// In this case, the property names directly match the desired JSON keys.
    private enum CodingKeys: String, CodingKey {
        case name, clickwrapId, domain, baseURL, cluster
    }
}
