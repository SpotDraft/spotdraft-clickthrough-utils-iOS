import Foundation

/**
 Defines the set of errors that can be thrown by the SpotDraft utility classes.
 
 Each case provides a clear indication of what went wrong, and `errorDescription`
 offers a human-readable message suitable for logging or developer-facing display.
 */
public enum ClickwrapError: Error, LocalizedError {
    /// The utils were used before `SpotDraftManager.initialize()` was called.
    case notInitialized
    
    /// The `ClickwrapConfig` provided during initialization was invalid.
    case invalidConfig(String)
    
    /// The device has no active network connection.
    case networkUnavailable
    
    /// An underlying networking error occurred (e.g., DNS failure, connection timeout).
    case networkError(underlying: Error)
    
    /// The API returned a non-successful HTTP status code (e.g., 4xx or 5xx).
    case apiError(statusCode: Int, body: String?)
    
    /// Failed to decode the JSON response from the server.
    case decodingError(underlying: Error)
    
    /// The server's response was malformed or missing required data.
    case invalidResponse(String)
    
    /// An attempt was made to submit acceptance before all required policies were accepted.
    case policiesNotAccepted

    /// A human-readable description of the error.
    public var errorDescription: String? {
        switch self {
        case .notInitialized:
            return UtilsConstants.ErrorMessages.notInitialized
        case .invalidConfig(let msg):
            return "\(UtilsConstants.ErrorMessages.invalidConfig) \(msg)"
        case .networkUnavailable:
            return UtilsConstants.ErrorMessages.networkUnavailable
        case .networkError(let e):
            return "\(UtilsConstants.ErrorMessages.networkError) \(e.localizedDescription)"
        case .apiError(let code, let body):
            return "\(UtilsConstants.ErrorMessages.apiError) \(code)). Body: \(body ?? "empty")"
        case .decodingError(let e):
            return "\(UtilsConstants.ErrorMessages.decodingError) \(e.localizedDescription)"
        case .invalidResponse(let reason):
            return "\(UtilsConstants.ErrorMessages.invalidResponse) \(reason)"
        case .policiesNotAccepted:
            return UtilsConstants.ErrorMessages.policiesNotAccepted
        }
    }
}
