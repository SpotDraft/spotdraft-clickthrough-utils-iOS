
import Foundation

public struct ClickwrapResponseModel: Codable {
    public let publicId: String?
    public let agreements: [RawAgreement]?
    public let settings: RawSettings?

    enum CodingKeys: String, CodingKey {
        case publicId = "public_id"
        case agreements
        case settings
    }

    public struct RawAgreement: Codable {
        public let id: Int
        public let currentVersion: RawVersion?

        enum CodingKeys: String, CodingKey {
            case id
            case currentVersion = "current_version"
        }
    }

    public struct RawVersion: Codable {
        public let id: Int?
        public let name: String?
        public let publicUrl: String?

        enum CodingKeys: String, CodingKey {
            case id
            case name
            case publicUrl = "public_url"
        }
    }

    public struct RawSettings: Codable {
        public let type: String?
        public let clickwrapTextsRaw: [ClickwrapTextRaw]?
        public let whitelistedDomains: [String]?

        enum CodingKeys: String, CodingKey {
            case type
            case clickwrapTextsRaw = "clickwrap_texts_raw"
            case whitelistedDomains = "whitelisted_domains"
        }
    }

    public struct ClickwrapTextRaw: Codable {
        public let text: String

        enum CodingKeys: String, CodingKey {
            case text
        }
    }
}
