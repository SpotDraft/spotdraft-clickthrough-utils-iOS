
import Foundation
import Combine
import UIKit
import SwiftUI

// MARK: - RegisterViewModel

/// Manages the state and logic for user registration. It handles user input, validates data,
/// interacts with the Clickwrap Utility, and manages UI feedback such as loading states,
/// error messages, and toast notifications.
class RegisterViewModel: ObservableObject, ClickwrapListener {
    // MARK: - Published Properties
    
    // User Input
    @Published var firstName = ""
    @Published var email = ""
    @Published var password = ""
    
    // Clickwrap Data
    @Published var clickwrap: Clickwrap?
    
    // UI State
    @Published var isLoading = true
    @Published var errorMessage: String?
    @Published var registrationSuccess = false
    @Published var showToast = false
    
    // MARK: - Public Methods
    
    /// Reloads the clickwrap configuration from UserDefaults or uses default values.
    func reloadClickwrapConfig() {
        let clickwrapId = UserDefaults.standard.string(forKey: Strings.userDefaultsClickwrapId) ?? AppConstants.singleCheckboxId
        let domain = UserDefaults.standard.string(forKey: Strings.userDefaultsDomain) ?? AppConstants.defaultDomain
        let baseURL = UserDefaults.standard.string(forKey: Strings.userDefaultsBaseURL) ?? AppConstants.defaultBaseUrl
        
        initializeClickwrap(clickwrapId: clickwrapId, domain: domain, baseURL: baseURL)
    }
    
    /// Toggles the acceptance status of a policy.
    /// - Parameter policyId: The ID of the policy to toggle.
    func togglePolicyAcceptance(policyId: Int) {
        SpotDraftManager.togglePolicyAcceptance(policyId: policyId)
    }
    
    /// Marks an agreement as viewed.
    /// - Parameter agreementId: The ID of the agreement to mark as viewed.
    func markAgreementAsViewed(agreementId: Int) {
        SpotDraftManager.markAgreementAsViewed(agreementId: agreementId)
    }
    
    /// Validates user input and policy acceptance before registering the user.
    func validateAndRegister() {
        guard validateInputs() else { return }
        
        isLoading = true
        errorMessage = nil
        SpotDraftManager.submitAcceptance(userIdentifier: email)
    }
    
    /// Resets all user input and UI state properties, and reloads the clickwrap configuration.
    func resetStates() {
        firstName = ""
        email = ""
        password = ""
        errorMessage = nil
        registrationSuccess = false
        reloadClickwrapConfig()
    }
    
    // MARK: - ClickwrapListener Callbacks
    
    /// Called when the clickwrap is ready and loaded.
    func onReady(clickwrap: Clickwrap) {
        self.isLoading = false
        self.clickwrap = clickwrap
    }
    
    /// Called when the acceptance status of a policy changes.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        guard let currentClickwrap = self.clickwrap else { return }
        
        let updatedPolicies = currentClickwrap.policies.map { policy -> Policy in
            if policy.id == policyId {
                return policy.copy(isAccepted: isAccepted)
            }
            return policy
        }
        
        self.clickwrap = currentClickwrap.copy(policies: updatedPolicies)
    }
    
    /// Called when the overall acceptance status of all policies changes.
    func onAllAcceptedChange(allAccepted: Bool) {
        // This can be used to enable/disable UI elements based on overall acceptance.
    }
    
    /// Called when an agreement has been viewed.
    func onAgreementViewed(agreementId: Int) {
        guard let currentClickwrap = self.clickwrap else { return }
        
        let updatedAgreements = currentClickwrap.agreements.map { agreement -> Agreement in
            if agreement.id == agreementId {
                return agreement.copy(isViewed: true)
            }
            return agreement
        }
        
        self.clickwrap = currentClickwrap.copy(agreements: updatedAgreements)
    }
    
    /// Called upon successful submission of policy acceptances.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.registrationSuccess = true
        self.showToast = true
        
        // Hide the toast after 2 seconds and then reset the states
        self.showToast = false
    }
    
    /// Called when an error occurs within the Clickwrap Utility.
    func onError(error: ClickwrapError) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription
    }
    
    /// Called when the policy re-acceptance status is determined.
    /// This is not used in the registration flow.
    func onPolicyReAcceptanceStatus(result: ReAcceptanceResult) {
        // This callback is for re-acceptance checks, not initial registration.
    }
    
    // MARK: - Private Helper Methods
    
    /// Initializes the Clickwrap Utility with the provided configuration.
    private func initializeClickwrap(clickwrapId: String, domain: String?, baseURL: String) {
        isLoading = true
        clickwrap = nil
        errorMessage = nil
        
        guard !clickwrapId.isEmpty, !baseURL.isEmpty else {
            self.isLoading = false
            self.errorMessage = Strings.missingClickwrapConfigurationError
            return
        }
        
        do {
            let config = ClickwrapConfig(
                clickwrapId: clickwrapId,
                packageId: Bundle.main.bundleIdentifier ?? "",
                baseURL: baseURL,
                domain: domain,
                enableLogging: true
            )
            try SpotDraftManager.initialize(application: .shared, config: config)
            SpotDraftManager.setClickwrapListener(listener: self)
            SpotDraftManager.loadClickwrap()
        } catch {
            self.isLoading = false
            self.errorMessage = error.localizedDescription
        }
    }
    
    /// Validates the user's registration inputs.
    /// - Returns: `true` if the inputs are valid, otherwise `false`.
    private func validateInputs() -> Bool {
        if firstName.isEmpty {
            errorMessage = Strings.firstNameEmptyError
            return false
        }
        
        if !isValidEmail(email) {
            errorMessage = Strings.invalidEmailAddressError
            return false
        }
        
        if password.count < 6 {
            errorMessage = Strings.passwordLengthError
            return false
        }
        
        if !SpotDraftManager.isAllAccepted() {
            errorMessage = Strings.acceptAllPoliciesError
            return false
        }
        
        errorMessage = nil
        return true
    }
    
    /// Checks if the provided email has a valid format.
    /// - Parameter email: The email string to validate.
    /// - Returns: `true` if the email is valid, otherwise `false`.
    private func isValidEmail(_ email: String) -> Bool {
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", Strings.emailRegexPattern)
        return emailPredicate.evaluate(with: email)
    }
}
