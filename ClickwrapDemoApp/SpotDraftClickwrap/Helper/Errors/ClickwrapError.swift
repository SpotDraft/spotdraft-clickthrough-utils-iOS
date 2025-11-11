
import Foundation

/// A sealed class representing all custom errors that can occur within the SpotDraft Clickwrap utility.
///
/// Using a sealed class allows for exhaustive `when` statements, ensuring that all possible
/// error types are handled gracefully. Each error type provides a descriptive message
/// to aid in debugging and user feedback.
public enum ClickwrapError: Error, LocalizedError {
    /// Indicates that the utility has not been initialized via `SpotDraftManager.initialize()`
    /// before one of its operational methods was called.
    case notInitialized
    /// Indicates that the provided `ClickwrapConfig` was invalid.
    ///
    /// - Parameter message: A specific reason why the configuration was considered invalid.
    ///               E.g., "clickwrapId must not be empty."
    case invalidConfig(message: String)
    /// Indicates that a submission was attempted before all required policies were accepted.
    /// This is a business logic error, preventing incomplete submissions.
    case policiesNotAccepted
    /// A general-purpose error for network-related issues that are not covered by more specific
    /// error types like `apiError` or `networkUnavailable`.
    ///
    /// - Parameter underlyingError: The original `Error` that caused this network error, useful for debugging.
    case networkError(underlyingError: Error)
    /// Indicates that the API returned a non-2xx HTTP status code.
    ///
    /// - Parameters:
    ///   - statusCode: The HTTP status code returned by the server (e.g., 404, 500).
    ///   - body: An optional string containing the raw response body from the server, which may
    ///             contain a more detailed error message.
    case apiError(statusCode: Int, body: String?)
    /// Indicates that the util failed to decode the JSON response from the API.
    /// This typically happens if the response format changes unexpectedly or is malformed.
    ///
    /// - Parameter underlyingError: The original `Error` that occurred during decoding.
    case decodingError(underlyingError: Error)
    /// Indicates that the API response, while structurally valid JSON, was semantically incorrect
    /// or missing crucial data (e.g., a clickwrap with no agreements).
    ///
    /// - Parameter message: A specific explanation of what was invalid about the response.
    case invalidResponse(message: String)
    /// Indicates that there is no active internet connection available on the device.
    /// This is a specific type of network error that can be handled distinctly, for example,
    /// by prompting the user to check their connection.
    case networkUnavailable
    /// Represents an unknown or unhandled error.
    ///
    /// - Parameter message: A descriptive message for the unknown error.
    case unknownError(message: String)

    public var errorDescription: String? {
        switch self {
        case .notInitialized:
            return UtilsConstants.ErrorMessages.notInitialized
        case .invalidConfig(let message):
            return "\(UtilsConstants.ErrorMessages.invalidConfig) \(message)"
        case .policiesNotAccepted:
            return UtilsConstants.ErrorMessages.policiesNotAccepted
        case .networkError(let underlyingError):
            return "\(UtilsConstants.ErrorMessages.networkError) \(underlyingError.localizedDescription)"
        case .apiError(let statusCode, let body):
            let bodyString = body ?? UtilsConstants.ErrorMessages.emptyBody
            return "\(UtilsConstants.ErrorMessages.apiError) \(statusCode)). Body: \(bodyString)"
        case .decodingError(let underlyingError):
            return "\(UtilsConstants.ErrorMessages.decodingError) \(underlyingError.localizedDescription)"
        case .invalidResponse(let message):
            return "\(UtilsConstants.ErrorMessages.invalidResponse) \(message)"
        case .networkUnavailable:
            return UtilsConstants.ErrorMessages.networkUnavailable
        case .unknownError(let message):
            return "\(UtilsConstants.ErrorMessages.unknownError): \(message)"
        }
    }
}
