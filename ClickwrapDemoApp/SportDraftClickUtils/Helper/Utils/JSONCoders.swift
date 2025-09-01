import Foundation

/// Provides centralized JSON encoder and decoder instances for the Utils.
internal enum JSONCoders {
    /// A `JSONEncoder` configured with a `convertToSnakeCase` key encoding strategy.
    static let encoder: JSONEncoder = {
        let enc = JSONEncoder()
        enc.keyEncodingStrategy = .convertToSnakeCase
        return enc
    }()

    /// A `JSONDecoder` configured with a `convertFromSnakeCase` key decoding strategy.
    static let decoder: JSONDecoder = {
        let dec = JSONDecoder()
        dec.keyDecodingStrategy = .convertFromSnakeCase
        return dec
    }()
}
