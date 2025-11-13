
import Foundation

/// A request model used to send the consent status of a user for various Clickwrap agreements
/// to the backend. This typically includes the user's identifier and details about
/// which agreements they have clicked (consented to).
public struct ConsentStatusRequest: Codable {
    /// A unique identifier for the user whose consent status is being reported.
    let userIdentifier: String
    
    /// Optional: Additional custom information related to the user or the consent event.
    /// This can be any JSON-encodable data.
    let additionalCustomInformation: [String: AnyCodable]?
    
    /// Optional: Information related to key pointers, which might be used for tracking
    /// or linking consent events to other system data.
    let keyPointerInformation: [String: AnyCodable]?
    
    /// An array of `AgreementConsentStatus` objects, each detailing the consent status
    /// for a specific agreement.
    let agreements: [AgreementConsentStatus]?

    /// Coding keys to map Swift property names to the corresponding JSON keys
    /// expected by the backend API.
    enum CodingKeys: String, CodingKey {
        case userIdentifier = "user_identifier"
        case additionalCustomInformation = "additional_custom_information"
        case keyPointerInformation = "key_pointer_information"
        case agreements = "agreements"
    }
}

/// A nested structure within `ConsentStatusRequest` that represents the consent status
/// for a single Clickwrap agreement.
public struct AgreementConsentStatus: Codable {
    /// The unique identifier of the agreement.
    let id: Int
    
    /// The specific version identifier of the agreement.
    let versionId: Int
    
    /// A boolean indicating whether the user has clicked (consented to) this agreement.
    let hasClicked: Bool

    /// Coding keys to map Swift property names to the corresponding JSON keys.
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case versionId = "version_id"
        case hasClicked = "has_clicked"
    }
}

/// A type-erasing wrapper that allows encoding and decoding of values of any type
/// that conforms to `Codable` within a dictionary or array.
/// This is particularly useful when dealing with JSON structures where the type
/// of a value might not be known at compile time (e.g., `additionalCustomInformation`).
public struct AnyCodable: Codable {
    /// The underlying value, which can be of any type.
    public let value: Any

    /// Initializes `AnyCodable` with a given value.
    /// - Parameter value: The value to wrap.
    public init(_ value: Any) {
        self.value = value
    }

    /// Initializes `AnyCodable` by decoding from a `Decoder`.
    /// It attempts to decode the value into various common types (String, Int, Double, Bool, Array, Dictionary)
    /// until a successful decode is achieved.
    /// - Parameter decoder: The decoder to read data from.
    /// - Throws: `DecodingError.dataCorruptedError` if the value cannot be decoded into any supported type.
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable value cannot be decoded")
        }
    }

    /// Encodes the `AnyCodable` value into an `Encoder`.
    /// It attempts to encode the underlying `value` based on its runtime type.
    /// - Parameter encoder: The encoder to write data to.
    /// - Throws: An error if the value cannot be encoded.
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let string = value as? String {
            try container.encode(string)
        } else if let int = value as? Int {
            try container.encode(int)
        } else if let double = value as? Double {
            try container.encode(double)
        } else if let bool = value as? Bool {
            try container.encode(bool)
        } else if let array = value as? [Any?] {
            try container.encode(array.map { AnyCodable($0 ?? "") })
        } else if let dictionary = value as? [String: Any?] {
            try container.encode(dictionary.mapValues { AnyCodable($0 ?? "") })
        } else if let value = value as Any? {
            // Fallback for other types, encoding them as their string description.
            // This might not be ideal for all types and could lead to data loss
            // if the string representation is not sufficient for re-decoding.
            try container.encode(String(describing: value))
        } else {
            try container.encodeNil()
        }
    }
}
