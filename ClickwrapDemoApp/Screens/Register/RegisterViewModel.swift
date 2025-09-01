import Foundation
import SwiftUI

/**
 The ViewModel for the registration screen, acting as the brain for the `RegisterView`.
 
 This class is the central point of logic for the entire registration flow. It is responsible for:
 1.  **State Management**: It holds and publishes all state required by the `RegisterView`.
 2.  **Business Logic**: It performs user input validation via clear, reusable computed properties.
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
    @Published var allRequiredAccepted: Bool = false
    
    // MARK: - Computed Properties (Input Validation)
            
    /// Validates that the first name is not empty.
    var isFirstNameValid: Bool {
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Validates the email format using a regular expression.
    var isEmailValid: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
    
    /// Validates password strength (at least 8 characters with one number).
    var isPasswordStrong: Bool {
        let passwordRegex = "^(?=.*[0-9]).{8,}$"
        return NSPredicate(format: "SELF MATCHES %@", passwordRegex).evaluate(with: password)
    }
    
    /// A composite validation property that checks all form fields and policy acceptance.
    var isFormValid: Bool {
        isFirstNameValid && isEmailValid && isPasswordStrong && allRequiredAccepted
    }
    
    // MARK: - Private Properties
            
    /// A map to quickly find an agreement's ID from its public URL, used for tracking views.
    private(set) var agreementUrlMap: [URL: Int] = [:]
    
    /// The unique identifier for the clickwrap configuration to be loaded.
    private let clickwrapId: String
    
    /// A reference to the shared `SpotDraftManager` instance.
    let spotDraftManager = SpotDraftManager.shared
    
    // MARK: - Initializer
            
    init(clickwrapId: String) {
        self.clickwrapId = clickwrapId
        // Kicks off the asynchronous setup and data fetching process upon initialization.
        Task { await setupAndFetch() }
    }
    
    // MARK: - Public Methods
            
    /// Handles the user's intent to register. It validates inputs and calls the `SpotDraftManager`.
    func registerUser() async {
        guard validateInputs() else { return }
        
        isLoading = true
        errorMessage = nil
        do {
            try await spotDraftManager.submitAcceptance(userIdentifier: email)
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    // MARK: - Private Helper Methods
            
    /// Initializes the `SpotDraftManager` with the required configuration and triggers the initial data load.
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
    
    /// Validates all user inputs and updates the `errorMessage` property if any check fails.
    private func validateInputs() -> Bool {
        if !isFirstNameValid {
            errorMessage = "First name cannot be empty."
            return false
        }
        if !isEmailValid {
            errorMessage = "Please enter a valid email address."
            return false
        }
        if !isPasswordStrong {
            errorMessage = "Password must be at least 8 characters and include a number."
            return false
        }
        if !allRequiredAccepted {
            errorMessage = "Please accept the required policies to continue."
            return false
        }
        
        errorMessage = nil
        return true
    }
    
    /// Updates the local state of the view model after the `Clickwrap` data has been fetched.
    private func updateLocalState(from loadedClickwrap: Clickwrap) {
        var mutableClickwrap = loadedClickwrap
        
        // Creates a lookup map for URL -> agreementID for efficient view tracking.
        agreementUrlMap = Dictionary(
            uniqueKeysWithValues: mutableClickwrap.agreements.compactMap { agreement in
                guard let urlString = agreement.publicUrl, let url = URL(string: urlString) else { return nil }
                return (url, agreement.id)
            }
        )
        
        self.clickwrap = mutableClickwrap
        self.allRequiredAccepted = loadedClickwrap.policies.filter(\.isRequired).allSatisfy(\.isAccepted)
    }
}

// MARK: - ClickwrapListener Conformance
extension RegisterViewModel: ClickwrapListener {
    
    /// Called when the `SpotDraftManager` has successfully fetched the clickwrap data.
    func onReady(clickwrap: Clickwrap) {
        self.isLoading = false
        updateLocalState(from: clickwrap)
    }
    
    /// Called when a single policy's acceptance changes.
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        guard var currentClickwrap = clickwrap,
              let index = currentClickwrap.policies.firstIndex(where: { $0.id == policyId }) else { return }

        currentClickwrap.policies[index].isAccepted = isAccepted
        self.clickwrap = currentClickwrap
    }
    
    /// Called whenever the overall acceptance status of all *required* policies changes.
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        self.allRequiredAccepted = allAccepted
    }
    
    /// Called when the user's acceptance has been successfully submitted to the API.
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.registrationSuccess = true
    }
    
    /// Called for any error that occurs during the initialization, fetching, or submission process.
    func onError(_ error: Error) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription
    }
    
    /// Called when a user has viewed an agreement's full text.
    func onAgreementViewed(agreementId: Int, url: URL) {
        // Here you can handle any UI updates related to the viewed agreement, if necessary.
        // For example, marking it with a checkmark in the UI.
    }
}
