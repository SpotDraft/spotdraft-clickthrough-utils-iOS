import Foundation

/// Manages the business logic and state for clickwrap interactions,
/// acting as an intermediary between the UI/util and the data repository.
///
/// This service handles fetching clickwrap data, updating policy acceptance states,
/// and submitting user acceptances to the backend. It maintains the current state of
/// the loaded clickwrap, including policies and their acceptance status.
internal class ClickwrapService {

    /// The current in-memory `Clickwrap` data. This object holds the policies, agreements,
    /// and overall configuration of the clickwrap being managed. It is `nil` if no
    /// clickwrap has been loaded yet, or if `loadClickwrap` failed.
    private var clickwrap: Clickwrap?

    /// The `DefaultClickwrapRepository` used for data fetching and submission.
    private let repository: DefaultClickwrapRepository

    /// Initializes a new `ClickwrapService` with a given repository.
    /// - Parameter repository: The repository to be used for data operations.
    init(repository: DefaultClickwrapRepository) {
        self.repository = repository
    }

    /// Loads the clickwrap configuration and policies from the repository.
    ///
    /// Upon successful loading, if the clickwrap's display type is `.inline`,
    /// all policies are automatically marked as accepted, as per inline display logic.
    ///
    /// - Throws: `ClickwrapError.networkUnavailable` If there's no active internet connection.
    /// - Throws: `ClickwrapError.decodingError` If the fetched data cannot be parsed.
    /// - Throws: `ClickwrapError.apiError` If the API returns an error status.
    /// - Throws: `ClickwrapError.invalidResponse` If the API response structure is unexpected or incomplete.
    func loadClickwrap() async throws {
        let appContext = try SpotDraftManager.getAppContext()
        guard NetworkUtils.isNetworkAvailable(context: appContext) else {
            Logger.log(logLevel: .error, "\(UtilsConstants.LogCore.tagNetworkClient): \(UtilsConstants.ErrorMessages.errorNetworkUnavailable)")
            throw ClickwrapError.networkUnavailable
        }

        let fetchedData = try await repository.fetchClickwrap()
        clickwrap = fetchedData

        if fetchedData.displayType == DisplayType.inline {
            Logger.debug(UtilsConstants.LogCore.serviceInlineAutoAccept)
            updateAcceptanceStates(updatedPolicies: fetchedData.policies.map { $0.copy(isAccepted: true) })
        }

        Logger.info(String(format: UtilsConstants.LogCore.serviceClickwrapLoadedPolicies, fetchedData.policies.count))
    }

    /// Submits the user's acceptance of all currently accepted policies to the SpotDraft API.
    ///
    /// This method first validates that the service has been initialized with clickwrap data
    /// and that all required policies are currently accepted.
    ///
    /// - Parameter userIdentifier: A unique string identifying the user performing the acceptance.
    /// - Returns: The public ID of the successful submission, if returned by the API, otherwise `nil`.
    /// - Throws: `ClickwrapError.notInitialized` If `loadClickwrap()` has not been called or failed.
    /// - Throws: `ClickwrapError.policiesNotAccepted` If not all policies are currently marked as accepted.
    /// - Throws: `ClickwrapError.networkUnavailable` If there's an issue with the network during submission.
    /// - Throws: `ClickwrapError.apiError` If the API returns an error status during submission.
    /// - Throws: `ClickwrapError.decodingError` If the submission response cannot be parsed.
    func submitAcceptance(userIdentifier: String) async throws -> String? {
        let appContext = try SpotDraftManager.getAppContext()
        guard NetworkUtils.isNetworkAvailable(context: appContext) else {
            Logger.log(logLevel: .error, "\(UtilsConstants.LogCore.tagNetworkClient): \(UtilsConstants.ErrorMessages.errorNetworkUnavailable)")
            throw ClickwrapError.networkUnavailable
        }

        guard let data = clickwrap else {
            throw ClickwrapError.notInitialized
        }

        if !validateAllAccepted() {
            Logger.warn(UtilsConstants.LogCore.serviceSubmissionAttemptFail)
            throw ClickwrapError.policiesNotAccepted
        }

        return try await repository.submitAcceptance(
            userIdentifier: userIdentifier,
            clickwrapPublicId: data.publicId,
            policies: data.policies,
            agreements: data.agreements
        )
    }

    /// Updates the acceptance states for a given list of policies in the local clickwrap data.
    ///
    /// This method merges the `updatedPolicies` with the existing policies, preserving the
    /// state of policies not present in `updatedPolicies`. It ensures the `clickwrap` object
    /// is immutable by creating a new copy with the updated policies.
    ///
    /// - Parameter updatedPolicies: A list of `Policy` objects whose acceptance states have changed.
    func updateAcceptanceStates(updatedPolicies: [Policy]) {
        guard let currentData = clickwrap else { return } // No clickwrap loaded, nothing to update

        let updated = currentData.policies.map { policy in
            updatedPolicies.first { $0.id == policy.id } ?? policy
        }
        clickwrap = currentData.copy(policies: updated)
        Logger.debug(String(format: UtilsConstants.LogCore.serviceUpdatedAcceptance, updatedPolicies.count))
    }

    /// Marks a specific agreement as "viewed" in the local clickwrap data.
    ///
    /// This is typically used to track when a user has opened and reviewed the full text
    /// of an agreement. It creates a new `Clickwrap` instance with the updated agreement
    /// to maintain immutability.
    ///
    /// - Parameter agreementId: The unique ID of the agreement to mark as viewed.
    func markAgreementAsViewed(agreementId: Int) {
        Logger.info(String(format: UtilsConstants.LogCore.clickwrapServiceMarkAgreementViewed, agreementId))
        guard let currentData = clickwrap else { return } // No clickwrap loaded, nothing to update

        let updatedAgreements = currentData.agreements.map { agreement in
            if agreement.id == agreementId { return agreement.copy(isViewed: true) } else { return agreement }
        }
        clickwrap = currentData.copy(agreements: updatedAgreements)
        Logger.debug(String(format: UtilsConstants.LogCore.serviceAgreementViewed, agreementId))
    }

    /// Toggles the acceptance state for a single policy, or all policies if the
    /// display type is `.singleCheckbox`.
    ///
    /// - For `.singleCheckbox`: If not all policies are accepted, all become accepted.
    ///   If all are accepted, all become unaccepted. This simulates a "select all" toggle.
    /// - For `.multipleCheckbox`: Only the policy with `policyId` has its acceptance
    ///   state flipped.
    /// - For `.inline` or `.unknown`: No action is taken,
    ///   as these display types don't typically involve explicit user toggling of acceptance.
    ///
    /// - Parameter policyId: The ID of the policy to toggle (relevant for `.multipleCheckbox`).
    /// - Returns: A list of all policies with their updated acceptance states, or `nil`
    ///            if no clickwrap is loaded or the display type doesn't support explicit toggling.
    func toggleAcceptance(policyId: Int) -> [Policy]? {
        Logger.info(String(format: UtilsConstants.LogCore.clickwrapServiceToggleAcceptance, policyId))
        guard let currentData = clickwrap else {
            Logger.warn(UtilsConstants.LogCore.serviceToggleFailNoClickwrap)
            return nil
        }

        var updatedPolicies: [Policy]?

        switch currentData.displayType {
        case .singleCheckbox:
            let shouldAcceptAll = !validateAllAccepted()
       
            updatedPolicies = currentData.policies.map { $0.copy(isAccepted: shouldAcceptAll) }
        case .multipleCheckbox:
            updatedPolicies = currentData.policies.map { policy in
                if policy.id == policyId {
                    Logger.debug(String(format: UtilsConstants.LogCore.serviceTogglePolicy, policy.id, String(describing: policy.isAccepted), String(describing: !policy.isAccepted)))
                    return policy.copy(isAccepted: !policy.isAccepted)
                } else {
                    return policy
                }
            }
        case .inline, .unknown:
            Logger.debug(String(format: UtilsConstants.LogCore.serviceToggleNotSupported, String(describing: currentData.displayType)))
            return nil // No action for these types
        }

        if let updatedPolicies = updatedPolicies {
            clickwrap = currentData.copy(policies: updatedPolicies)
        }

        return updatedPolicies
    }

    /// Validates whether all policies in the currently loaded clickwrap are marked as accepted.
    ///
    /// This method iterates through all policies and checks their `isAccepted` status.
    ///
    /// - Returns: `true` if all policies are accepted, `false` otherwise or if no clickwrap is loaded.
    func validateAllAccepted() -> Bool {
        Logger.debug(UtilsConstants.LogCore.clickwrapServiceValidateAllAccepted)
        guard let policies = clickwrap?.policies else { return false }
        return policies.allSatisfy { $0.isAccepted }
    }

    /// Returns a copy of the current `Clickwrap` data managed by the service.
    ///
    /// - Returns: A `Clickwrap` object, or `nil` if no clickwrap has been loaded.
    func getClickwrap() -> Clickwrap? {
        Logger.debug(UtilsConstants.LogCore.clickwrapServiceReturnClickwrap)
        return clickwrap
    }

    /// Clears the currently loaded clickwrap data by setting the internal clickwrap object to `nil`.
    /// This ensures that no stale data is held after operations like submission.
    func clearClickwrapData() {
        Logger.info(UtilsConstants.LogCore.clickwrapServiceClearData)
        clickwrap = nil
    }

    /// Checks the user's consent status for the currently loaded clickwrap.
    ///
    /// - Parameter userIdentifier: The unique identifier for the user.
    /// - Returns: A `ConsentStatusResponse` indicating the user's consent status.
    /// - Throws: `ClickwrapError.networkUnavailable` If there is no active internet connection.
    /// - Throws: `ClickwrapError.apiError` If the API returns a non-2xx HTTP status code.
    /// - Throws: `ClickwrapError.decodingError` If the API response cannot be deserialized.
    /// - Throws: `ClickwrapError.networkError` For other underlying networking issues.
    func checkConsentStatus(userIdentifier: String) async throws -> ConsentStatusResponse {
        Logger.info(String(format: UtilsConstants.LogCore.clickwrapServiceCheckConsentStatus, userIdentifier, clickwrap?.publicId ?? "N/A"))

        let appContext = try SpotDraftManager.getAppContext()
        guard NetworkUtils.isNetworkAvailable(context: appContext) else {
            Logger.log(logLevel: .error, "\(UtilsConstants.LogCore.tagNetworkClient): \(UtilsConstants.ErrorMessages.errorNetworkUnavailable)")
            throw ClickwrapError.networkUnavailable
        }

        return try await repository.checkConsentStatus(userIdentifier: userIdentifier)
    }
}

