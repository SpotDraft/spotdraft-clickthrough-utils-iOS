import Foundation
import Combine
import UIKit

// MARK: - HomeViewModel

/// Manages the state and logic for the Home screen, with a primary focus on handling
/// policy re-acceptance flows. It conforms to the `ClickwrapListener` protocol to receive
/// and process updates from the `SpotDraftManager`.
class HomeViewModel: ObservableObject, ClickwrapListener {
    // MARK: - Published Properties
    
    // UI State
    /// Controls the visibility of the policy re-acceptance dialog.
    @Published var showReAcceptanceDialog = false
    /// Indicates whether a long-running operation (e.g., submission) is in progress.
    @Published var isLoading = false
    /// An optional error message to be displayed to the user.
    @Published var errorMessage: String?
    /// Indicates whether the system is currently checking for policy updates.
    @Published var isCheckingPolicies = false
    /// A message related to the policy check status (e.g., loading, required, up-to-date).
    @Published var policyCheckMessage: String?
    
    // Dialog State
    /// The `Clickwrap` object for the re-acceptance dialog.
    @Published var dialogClickwrap: Clickwrap?
    /// Indicates whether all policies in the dialog have been accepted.
    @Published var allPoliciesAcceptedInDialog = false
    
    // MARK: - Initialization
    
    /// Initializes the view model and registers it as the `ClickwrapListener`.
    init() {
        SpotDraftManager.setClickwrapListener(listener: self)
    }
    
    // MARK: - Public Methods
    
    /// Initiates a check for policy re-acceptance for the given user.
    /// - Parameter userIdentifier: The unique identifier of the user.
    func checkForPolicyReAcceptance(userIdentifier: String) {
        isCheckingPolicies = true
        policyCheckMessage = Strings.checkingPolicyUpdate
        errorMessage = nil
        SpotDraftManager.checkForPolicyReAcceptance(userIdentifier: userIdentifier)
    }
    
    /// Toggles the acceptance status of a policy within the dialog.
    /// - Parameter policyId: The ID of the policy to toggle.
    func togglePolicyAcceptanceInDialog(policyId: Int) {
        SpotDraftManager.togglePolicyAcceptance(policyId: policyId)
    }
    
    /// Marks an agreement within the dialog as viewed.
    /// - Parameter agreementId: The ID of the agreement to mark as viewed.
    func markAgreementAsViewedInDialog(agreementId: Int) {
        SpotDraftManager.markAgreementAsViewed(agreementId: agreementId)
    }
    
    /// Submits the user's re-acceptance of policies.
    /// - Parameter userIdentifier: The unique identifier of the user.
    func submitReAcceptance(userIdentifier: String) {
        guard let clickwrap = dialogClickwrap else {
            errorMessage = Strings.userSessionMissing
            return
        }
        
        guard clickwrap.policies.allSatisfy({ $0.isAccepted }) else {
            errorMessage = Strings.acceptAllPoliciesToContinue
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        SpotDraftManager.submitAcceptance(userIdentifier: userIdentifier)
    }
    
    // MARK: - ClickwrapListener Callbacks
    
    /// Called when the policy re-acceptance status is determined.
    func onPolicyReAcceptanceStatus(result: ReAcceptanceResult) {
        self.isCheckingPolicies = false
        switch result {
        case .required(let clickwrap, let isRequiredAcceptance):
            self.handleReAcceptanceRequired(clickwrap: clickwrap, isRequired: isRequiredAcceptance)
        case .notRequired:
            self.handleReAcceptanceNotRequired()
        case .error(let error):
            self.handleError(error)
        }
    }
    
    /// Called when the clickwrap is ready.
    func onReady(clickwrap: Clickwrap) {
        // This is handled by onPolicyReAcceptanceStatus, so no action is needed here.
    }
    
    /// Called when the acceptance status of a policy changes.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        guard let currentClickwrap = self.dialogClickwrap else { return }
        
        let updatedPolicies = currentClickwrap.policies.map { policy -> Policy in
            return policy.id == policyId ? policy.copy(isAccepted: isAccepted) : policy
        }
        
        self.dialogClickwrap = currentClickwrap.copy(policies: updatedPolicies)
        self.allPoliciesAcceptedInDialog = self.dialogClickwrap?.policies.allSatisfy { $0.isAccepted } ?? false
    }
    
    /// Called when the overall acceptance status of all policies changes.
    func onAllAcceptedChange(allAccepted: Bool) {
        self.allPoliciesAcceptedInDialog = allAccepted
    }
    
    /// Called when an agreement has been viewed.
    func onAgreementViewed(agreementId: Int) {
        guard let currentClickwrap = self.dialogClickwrap else { return }
        
        let updatedAgreements = currentClickwrap.agreements.map { agreement -> Agreement in
            return agreement.id == agreementId ? agreement.copy(isViewed: true) : agreement
        }
        
        self.dialogClickwrap = currentClickwrap.copy(agreements: updatedAgreements)
    }
    
    /// Called upon successful submission of policy acceptances.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.showReAcceptanceDialog = false
        self.policyCheckMessage = Strings.policiesReacceptedSuccessfully
    }
    
    /// Called when an error occurs within the Clickwrap Utility.
    func onError(error: ClickwrapError) {
        self.isLoading = false
        self.handleError(error)
    }
    
    // MARK: - Private Helper Methods
    
    /// Handles the case where policy re-acceptance is required.
    private func handleReAcceptanceRequired(clickwrap: Clickwrap, isRequired: Bool) {
        self.dialogClickwrap = clickwrap
        self.showReAcceptanceDialog = isRequired
        self.policyCheckMessage = isRequired ? Strings.policyReacceptanceRequired : Strings.olderVersionAccepted
        Logger.info("\(Strings.homeViewModelPolicyReacceptanceRequiredLog)\(isRequired)")
    }
    
    /// Handles the case where policy re-acceptance is not required.
    private func handleReAcceptanceNotRequired() {
        self.showReAcceptanceDialog = false
        self.policyCheckMessage = Strings.allPoliciesUpToDate
        Logger.info(Strings.homeViewModelNoPolicyReacceptanceRequiredLog)
    }
    
    /// Handles an error from the Clickwrap Utility.
    private func handleError(_ error: Error) {
        self.showReAcceptanceDialog = false
        self.errorMessage = error.localizedDescription
        self.policyCheckMessage = error.localizedDescription
        Logger.error("\(Strings.homeViewModelErrorCheckingPolicyReacceptanceLog)\(error.localizedDescription)")
    }
}
