
import Foundation

/// A top-level response model for Clickwrap API calls.
/// This structure encapsulates all the data returned by the API for a Clickwrap request,
/// including its public identifier, associated agreements, and various settings.
public struct ClickwrapResponseModel: Codable {
    /// The public identifier of the Clickwrap. This is often used for external referencing.
    public let publicId: String?
    
    /// An array of `RawAgreement` objects, representing the individual agreements
    /// that are part of this Clickwrap.
    public let agreements: [RawAgreement]?
    
    /// An optional `RawSettings` object containing configuration details for the Clickwrap.
    public let settings: RawSettings?

    /// Coding keys to map Swift property names to the corresponding JSON keys
    /// received from the API response.
    enum CodingKeys: String, CodingKey {
        case publicId = "public_id"
        case agreements
        case settings
    }

    /// A nested structure representing a single agreement within a Clickwrap.
    /// It typically contains the agreement's unique ID and its current version details.
    public struct RawAgreement: Codable {
        /// The unique identifier for the agreement.
        public let id: Int
        
        /// The current version details of this agreement, encapsulated in a `RawVersion` object.
        public let currentVersion: RawVersion?

        /// Coding keys for `RawAgreement`.
        enum CodingKeys: String, CodingKey {
            case id
            case currentVersion = "current_version"
        }
    }

    /// A nested structure representing a specific version of an agreement.
    /// It includes details like the version ID, name, and a public URL to view the agreement content.
    public struct RawVersion: Codable {
        /// The unique identifier for this version of the agreement.
        public let id: Int?
        
        /// The name or title of this agreement version.
        public let name: String?
        
        /// The public URL where the content of this agreement version can be accessed.
        public let publicUrl: String?

        /// Coding keys for `RawVersion`.
        enum CodingKeys: String, CodingKey {
            case id
            case name
            case publicUrl = "public_url"
        }
    }

    /// A nested structure containing various settings and configurations for the Clickwrap.
    /// This can include the type of Clickwrap, raw text content, and whitelisted domains.
    public struct RawSettings: Codable {
        /// The type of the Clickwrap (e.g., "standard", "reacceptance").
        public let type: String?
        
        /// An array of `ClickwrapTextRaw` objects, which might contain raw text content
        /// or specific phrases related to the Clickwrap.
        public let clickwrapTextsRaw: [ClickwrapTextRaw]?
        
        /// An array of domains that are whitelisted for this Clickwrap, potentially for embedding or display purposes.
        public let whitelistedDomains: [String]?

        /// Coding keys for `RawSettings`.
        enum CodingKeys: String, CodingKey {
            case type
            case clickwrapTextsRaw = "clickwrap_texts_raw"
            case whitelistedDomains = "whitelisted_domains"
        }
    }

    /// A nested structure representing a raw text component within the Clickwrap settings.
    /// This is typically used to hold specific text strings that are part of the Clickwrap's configuration.
    public struct ClickwrapTextRaw: Codable {
        /// The actual text content.
        public let text: String

        /// Coding keys for `ClickwrapTextRaw`.
        enum CodingKeys: String, CodingKey {
            case text
        }
    }
}
