import Foundation

/**
 An internal class that orchestrates core business logic and state management.
 
 This service acts as an intermediary between the public `SpotDraftManager` and the
 data layer (`ClickwrapRepository`). It is responsible for holding the current `Clickwrap` state,
 applying updates, and ensuring validation rules are enforced.
 */
internal final class ClickwrapService {
    
    /// The data repository responsible for fetching and submitting clickwrap data.
    private let repository: ClickwrapRepository
    
    /// The current, in-memory representation of the loaded clickwrap data. This is the single source of truth for the utils' state.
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
     Validates the current state and submits the user's acceptance to the repository.
     - Parameter userIdentifier: A unique string identifying the user.
     - Returns: An optional `String` containing the submission's public ID upon success.
     - Throws: `ClickwrapError.notInitialized` if the clickwrap data has not been loaded, or
              `ClickwrapError.policiesNotAccepted` if validation fails.
     */
    func submitAcceptance(userIdentifier: String) async throws -> String? {
        guard let data = clickwrap else { throw ClickwrapError.notInitialized }
        guard validateAllRequiredAccepted() else { throw ClickwrapError.policiesNotAccepted }
        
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
     - Parameter agreementId: The ID of the agreement to mark as viewed.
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
            let allRequiredPolicies = currentData.policies.filter(\.isRequired)
            let shouldAcceptAll = !validateAllRequiredAccepted()
            
            var updatedPolicies: [Policy] = []
            for i in currentData.policies.indices where currentData.policies[i].isRequired {
                currentData.policies[i].isAccepted = shouldAcceptAll
                updatedPolicies.append(currentData.policies[i])
            }
            self.clickwrap = currentData
            return updatedPolicies
            
        case .multipleCheckboxes:
            if let index = currentData.policies.firstIndex(where: { $0.id == policyId }) {
                currentData.policies[index].isAccepted.toggle()
                let updatedPolicy = currentData.policies[index]
                self.clickwrap = currentData
                return [updatedPolicy]
            }
            return nil
            
        case .inline:
            // No action needed for inline display type
            return nil
            
        case .unknown:
            return nil
        }
    }
    
    /**
     Validates if all policies marked as `isRequired` have been accepted.
     This method serves as the single source of truth for overall acceptance status.
     - Returns: `true` if all required policies are accepted, `false` otherwise.
     */
    func validateAllRequiredAccepted() -> Bool {
        guard let policies = clickwrap?.policies else { return false }
        return policies.filter { $0.isRequired }.allSatisfy { $0.isAccepted }
    }
}
