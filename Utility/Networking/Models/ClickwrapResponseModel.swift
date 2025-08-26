import Foundation

/**
 Represents the top-level raw JSON structure returned from the `GET /clickwrap/{id}` API endpoint.
 
 This internal model and its nested structs are designed to match the API response one-to-one.
 They serve as an intermediate step for decoding the raw data before it is mapped into the final,
 user-friendly `Clickwrap` model that is exposed to the host application.
 */
internal struct ClickwrapResponseModel: Decodable {
    
    /// The unique public identifier (UUID) of the clickwrap package.
    let publicId: String?
    
    /// An array of raw agreement objects included in the package.
    let agreements: [RawAgreement]?
    
    /// The settings object that defines the presentation and text for the clickwrap.
    let settings: RawSettings?

    // MARK: - Nested Raw Models

    /// Represents a single legal agreement within the clickwrap package.
    struct RawAgreement: Decodable {
        /// The unique numeric identifier of the agreement.
        let id: Int
        /// The object containing details of the current version of this agreement.
        let currentVersion: RawVersion
        /// A flag indicating if acceptance of this agreement is mandatory.
        let isRequired: Bool?
    }
    
    /// Represents a specific version of a legal agreement.
    struct RawVersion: Decodable {
        /// The unique numeric identifier of the version.
        let id: Int
        /// The display name of the agreement (e.g., "Terms of Service").
        let name: String?
        /// The publicly accessible URL to view the full text of the agreement.
        let publicUrl: String?
    }
    
    /// Represents the configuration settings for the clickwrap's presentation.
    struct RawSettings: Decodable {
        /// The display type, e.g., "single_checkbox", "multiple_checkboxes", "inline".
        let type: String?
        /// An array of text strings used for the clickwrap's legal notice.
        let clickwrapTexts: [String]?
    }
}
