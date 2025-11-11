import Foundation

/// Represents the outcome of the policy re-acceptance check.
public enum ReAcceptanceResult {
    /// Indicates that the user needs to re-accept updated policies.
    ///
    /// - Parameters:
    ///   - clickwrap: The `Clickwrap` object containing updated policies and agreements.
    ///   - isRequiredAcceptance: A boolean indicating if acceptance is strictly required (e.g., user must accept to proceed).
    case required(clickwrap: Clickwrap, isRequiredAcceptance: Bool)

    /// Indicates that the user is already up-to-date and no re-acceptance is required.
    case notRequired

    /// Indicates that an error occurred while processing the re-acceptance workflow.
    /// - Parameter error: `ClickwrapError` containing details of the failure.
    case error(error: ClickwrapError)
}