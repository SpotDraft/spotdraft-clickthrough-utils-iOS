import Foundation
import SwiftUI

/**
 The ViewModel for the registration screen, acting as the brain for the `RegisterView`.
 
 This class is the central point of logic for the entire registration flow. It is responsible for:
 1.  **State Management**: It holds and publishes all state required by the `RegisterView`.
 2.  **Business Logic**: It performs user input validation and interacts with the `SpotDraftManager`.
 3.  **Coordination**: It initializes and communicates with the `SpotDraftManager`.
 4.  **Event Handling**: It conforms to `ClickwrapListener` to manage
     the flow of data and user actions between the view and the SpotDraft utility.
 */
@MainActor
final class RegisterViewModel: ObservableObject {
    
    // MARK: - Published Properties (State for the View)
            
    @Published var firstName: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = true
    @Published var errorMessage: String?
    @Published var registrationSuccess: Bool = false
    @Published var clickwrap: Clickwrap?
    @Published var allPoliciesAccepted: Bool = false
    
    // MARK: - Computed Properties (Input Validation)
            
    // The individual `isValid` properties are removed as per the request.
    // The `isFormValid` will now be handled directly by `validateInputs()`.
    
    /// A composite validation property that checks if all form fields are filled and policies accepted.
    /// This property now simply reflects the outcome of `validateInputs()` for the current state.
    var isFormValid: Bool {
        // For simplicity and to reflect the combined validation,
        // we can check if there's currently no error message AND all policies are accepted.
        // A more robust solution might re-run `validateInputs` here if this was used
        // to enable/disable a button dynamically without user interaction.
        // For this specific setup where `validateInputs` is called on action,
        // this can be simplified.
        errorMessage == nil && allPoliciesAccepted &&
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty &&
        !email.trimmingCharacters(in: .whitespaces).isEmpty &&
        !password.isEmpty
    }
    
    // MARK: - Private Properties
            
    /// A map to quickly find an agreement's ID from its public URL, used for tracking which agreements have been viewed.
    private(set) var agreementUrlMap: [URL: Int] = [:]
    
    /// The unique identifier for the clickwrap configuration to be loaded.
    private let clickwrapId: String
    
    /// A reference to the shared `SpotDraftManager` instance, used for interacting with the clickwrap utility.
    let spotDraftManager = SpotDraftManager.shared
    
    // MARK: - Initializer
            
    init(clickwrapId: String) {
        self.clickwrapId = clickwrapId
        // Kicks off the asynchronous setup and data fetching process upon initialization.
        Task { await setupAndFetch() }
    }
    
    // MARK: - Public Methods
            
    /// Handles the user's intent to register. It validates inputs and calls the `SpotDraftManager` to submit acceptance.
    func registerUser() async {
        guard validateInputs() else { return } // `validateInputs` now sets the error message
        
        isLoading = true
        errorMessage = nil // Clear any previous error message before attempting registration
        do {
            try await spotDraftManager.submitAcceptance(userIdentifier: email)
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Private Helper Methods
            
    /// Initializes the `SpotDraftManager` with the required configuration and triggers the initial data load for the clickwrap.
    private func setupAndFetch() async {
        isLoading = true
        errorMessage = nil
        do {
            let config = ClickwrapConfig(
                clickwrapId: self.clickwrapId,
                packageId: "com.spotdraft.ios-demo",
                baseURL: URL(string: "https://api.spotdraft.com/")!,
                domain: "https://demo.spotdraft.com",
                enableLogging: true
            )
            
            try await spotDraftManager.initialize(config: config, listener: self)
            try await spotDraftManager.loadClickwrap()
            
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    /**
     A generic method to validate if a given text input is not empty.
     - Parameters:
       - text: The string content of the input field.
       - message: The error message to set if the text is empty.
     - Returns: `true` if the text is not empty, `false` otherwise.
     */
    private func isInputValid(text: String, errorMessage message: String) -> Bool {
        if text.trimmingCharacters(in: .whitespaces).isEmpty {
            self.errorMessage = message
            return false
        }
        return true
    }

    /// Validates all user inputs based on simplicity rules and updates the `errorMessage` property if any check fails.
    /// Returns `true` if all inputs are valid, `false` otherwise.
    private func validateInputs() -> Bool {
        errorMessage = nil // Clear previous error messages at the start of validation
        
        if !isInputValid(text: firstName, errorMessage: "Please enter your first name.") { return false }
        if !isInputValid(text: email, errorMessage: "Please enter your email address.") { return false }
        if !isInputValid(text: password, errorMessage: "Please enter your password.") { return false }
        
        if !allPoliciesAccepted {
            errorMessage = "Please accept all policies to continue."
            return false
        }
        
        return true
    }
    
    /// Updates the local state of the view model after the `Clickwrap` data has been successfully fetched.
    /// This includes mapping agreement URLs for tracking and setting the initial policy acceptance status.
    private func updateLocalState(from loadedClickwrap: Clickwrap) {
        // Creates a lookup map from agreement public URL to agreement ID for efficient view tracking.
        agreementUrlMap = Dictionary(
            uniqueKeysWithValues: loadedClickwrap.agreements.compactMap { agreement in
                guard let urlString = agreement.publicUrl, let url = URL(string: urlString) else { return nil }
                return (url, agreement.id)
            }
        )
        
        self.clickwrap = loadedClickwrap
        // All policies must be accepted, as the concept of 'required' is removed.
        self.allPoliciesAccepted = loadedClickwrap.policies.allSatisfy(\.isAccepted)
    }
}

// MARK: - ClickwrapListener Conformance
extension RegisterViewModel: ClickwrapListener {
    
    /// Called when the `SpotDraftManager` has successfully fetched and processed the clickwrap data.
    /// This signals that the UI can now render the clickwrap policies.
    func onReady(clickwrap: Clickwrap) {
        self.isLoading = false
        updateLocalState(from: clickwrap)
    }
    
    /// Called when a single policy's acceptance changes due to user interaction.
    /// Updates the local `clickwrap` model to reflect the new state.
    /// - Parameters:
    ///   - policyId: The ID of the policy whose acceptance state changed.
    ///   - isAccepted: The new acceptance status of the policy.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        guard var currentClickwrap = clickwrap,
              let index = currentClickwrap.policies.firstIndex(where: { $0.id == policyId }) else { return }

        currentClickwrap.policies[index].isAccepted = isAccepted
        self.clickwrap = currentClickwrap
    }
    
    /// Called whenever the overall acceptance status of all policies changes.
    /// This property is crucial for enabling/disabling the registration button.
    /// - Parameter allAccepted: `true` if all policies are now accepted; otherwise, `false`.
    func onAllAcceptedChange(allAccepted: Bool) {
        self.allPoliciesAccepted = allAccepted
    }
    
    /// Called when the user's acceptance of the policies has been successfully submitted to the API.
    /// Triggers a navigation to the success screen.
    /// - Parameter submissionPublicId: The public ID of the successful submission, if provided by the API.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.registrationSuccess = true
    }
    
    /// Called for any error that occurs during the initialization, fetching, or submission process within the SpotDraft utility.
    /// Updates the `errorMessage` to be displayed to the user.
    /// - Parameter error: The `Error` object containing details about the issue.
    func onError(_ error: Error) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription
    }
    
    /// Called when a user has viewed an agreement's full text by clicking its URL.
    /// This method can be used to update UI elements or log the viewing event.
    /// - Parameters:
    ///   - agreementId: The ID of the agreement that was viewed.
    ///   - url: The URL of the agreement document.
    func onAgreementViewed(agreementId: Int, url: URL) {
        // Here you can handle any UI updates related to the viewed agreement, if necessary.
        // For example, marking it with a checkmark in the UI.
    }
}
