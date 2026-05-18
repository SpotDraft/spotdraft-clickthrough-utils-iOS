import Foundation

/// A type-erasing wrapper that allows encoding of values whose concrete type is not known
/// at compile time (e.g. values stored in `[String: Any]` dictionaries that must be sent
/// as JSON).
///
/// Used internally by `SubmissionRequestModel` to encode the dictionary-typed metadata
/// fields (`additionalCustomInformation`, `keyPointerInformation`, `externalMetadata`).
public struct AnyCodable: Codable {
    /// The underlying value.
    public let value: Any

    public init(_ value: Any) {
        self.value = value
    }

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
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "AnyCodable value cannot be decoded"
            )
        }
    }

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
        } else {
            try container.encode(String(describing: value))
        }
    }
}
