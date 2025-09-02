import Foundation

/**
 An internal class that orchestrates core business logic and state management for clickwrap interactions.
 
 This service acts as an intermediary between the public `SpotDraftManager` and the
 data layer (`ClickwrapRepository`). It is responsible for holding the current `Clickwrap` state,
 applying updates, and managing policy acceptance.
 */
internal final class ClickwrapService {
    
    /// The data repository responsible for fetching and submitting clickwrap data.
    private let repository: ClickwrapRepository
    
    /// The current, in-memory representation of the loaded clickwrap data. This is the single source of truth for the utility's state.
    private(set) var clickwrap: Clickwrap?
    
    /**
     Initializes the service with a data repository.
     - Parameter repository: An object conforming to `ClickwrapRepository` that will handle network operations.
     */
    init(repository: ClickwrapRepository) {
        self.repository = repository
    }
    
    /**
     Fetches the clickwrap data from the repository and updates the internal state.
     - Throws: `ClickwrapError` if the fetch operation fails.
     */
    func loadClickwrap() async throws {
        let fetchedData = try await repository.fetchClickwrap()
        self.clickwrap = fetchedData
    }
    
    /**
     Submits the user's acceptance of the currently loaded policies to the repository.
     - Parameter userIdentifier: A unique string identifying the user.
     - Returns: An optional `String` containing the submission's public ID upon success.
     - Throws: `ClickwrapError.notInitialized` if the clickwrap data has not been loaded, or
              `ClickwrapError.policiesNotAccepted` if not all policies are accepted (where applicable).
     */
    func submitAcceptance(userIdentifier: String) async throws -> String? {
        guard let data = clickwrap else { throw ClickwrapError.notInitialized }
        guard validateAllAccepted() else { throw ClickwrapError.policiesNotAccepted }
        
        return try await repository.submitAcceptance(
            userIdentifier: userIdentifier,
            clickwrapPublicId: data.publicId,
            policies: data.policies,
            agreements: data.agreements
        )
    }
    
    /**
     Updates the `isAccepted` state for one or more policies in the local `clickwrap` model.
     - Parameter updatedPolicies: An array of `Policy` objects with their new acceptance states.
     */
    func updateAcceptanceStates(for updatedPolicies: [Policy]) {
        guard var currentData = clickwrap else { return }
        
        for updatedPolicy in updatedPolicies {
            if let index = currentData.policies.firstIndex(where: { $0.id == updatedPolicy.id }) {
                currentData.policies[index].isAccepted = updatedPolicy.isAccepted
            }
        }
        self.clickwrap = currentData
    }
    
    /**
     Updates the `isViewed` state for a specific agreement in the local `clickwrap` model.
     - Parameters:
       - agreementId: The ID of the agreement to mark as viewed.
       - url: The URL of the agreement document that was opened.
     */
    func markAgreementAsViewed(agreementId: Int, url: URL) {
        guard var currentData = clickwrap else { return }
        
        if let index = currentData.agreements.firstIndex(where: { $0.id == agreementId }) {
            // Only update if the state is changing to avoid redundant work.
            if !currentData.agreements[index].isViewed {
                currentData.agreements[index].isViewed = true
                self.clickwrap = currentData
            }
        }
    }
    
    /**
     Toggles the acceptance state of policies based on the clickwrap's display type.
     
     - Parameter policyId: The ID of the policy that was toggled.
     - Returns: An array of `Policy` objects that were updated, or `nil` if no change occurred.
     */
    func toggleAcceptance(policyId: Int) -> [Policy]? {
        guard var currentData = clickwrap else { return nil }
        
        switch currentData.displayType {
        case .singleCheckbox:
            // For single checkbox, toggling any policy toggles all policies.
            let shouldAcceptAll = !validateAllAccepted()
            
            var updatedPolicies: [Policy] = []
            for i in currentData.policies.indices {
                currentData.policies[i].isAccepted = shouldAcceptAll
                updatedPolicies.append(currentData.policies[i])
            }
            self.clickwrap = currentData
            return updatedPolicies
            
        case .multipleCheckboxes:
            // For multiple checkboxes, toggle only the specific policy.
            if let index = currentData.policies.firstIndex(where: { $0.id == policyId }) {
                currentData.policies[index].isAccepted.toggle()
                let updatedPolicy = currentData.policies[index]
                self.clickwrap = currentData
                return [updatedPolicy]
            }
            return nil
            
        case .inline:
            // No action needed for inline display type, as acceptance is automatic.
            return nil
            
        case .unknown:
            return nil
        }
    }
    
    /**
     Validates if all policies requiring acceptance have been accepted.
     This method serves as the single source of truth for overall acceptance status.
     - Returns: `true` if all applicable policies are accepted, `false` otherwise.
     */
    func validateAllAccepted() -> Bool {
        guard let policies = clickwrap?.policies else { return false }
        // All policies must be accepted, as the 'required' concept is removed.
        return policies.allSatisfy { $0.isAccepted }
    }
}
