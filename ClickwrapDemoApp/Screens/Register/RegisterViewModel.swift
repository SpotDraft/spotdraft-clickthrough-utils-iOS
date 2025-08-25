import Foundation
import SwiftUI

/**
 The ViewModel for the registration screen, acting as the brain for the `RegisterView`.
 
 This class is the central point of logic for the entire registration flow. It is responsible for:
 1.  **State Management**: It holds and publishes all state required by the `RegisterView`, such as
     user input (`firstName`, `email`), UI state (`isLoading`), and data models (`clickwrap`).
 2.  **Business Logic**: It performs all user input validation via clear, reusable computed properties.
 3.  **Coordination**: It initializes and communicates with the `SpotDraftManager` to fetch clickwrap
     data and submit user acceptance, decoupling the view from the core utility.
 4.  **Event Handling**: It conforms to `ClickwrapListener` to react to asynchronous events from the
     manager and `ClickwrapEventHandler` to handle user interactions delegated from the view.
 */
@MainActor
final class RegisterViewModel: ObservableObject {
        
    @Published var firstName: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = true
    @Published var errorMessage: String?
    @Published var registrationSuccess: Bool = false
    @Published var clickwrap: Clickwrap?
    @Published var allRequiredAccepted: Bool = false
        
    var isFirstNameValid: Bool {
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var isEmailValid: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
    
    var isPasswordStrong: Bool {
        let passwordRegex = "^(?=.*[0-9]).{8,}$"
        return NSPredicate(format: "SELF MATCHES %@", passwordRegex).evaluate(with: password)
    }
    
    var isFormValid: Bool {
        isFirstNameValid && isEmailValid && isPasswordStrong && allRequiredAccepted
    }
        
    private(set) var agreementUrlMap: [URL: Int] = [:]
    private let clickwrapId: String
    private let spotDraftManager = SpotDraftManager.shared
        
    init(clickwrapId: String) {
        self.clickwrapId = clickwrapId
        Task { await setupAndFetch() }
    }
        
    /// Initializes the `SpotDraftManager` and triggers the initial data load.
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
            
            // CORRECTED: Added 'await' before the call to the actor's method.
            // Any method on an actor (`SpotDraftManager`) must be awaited when called
            // from a non-actor context like this view model, as it's an asynchronous operation.
            try await spotDraftManager.initialize(config: config, listener: self)
            
            // Start the asynchronous data loading process.
            try await spotDraftManager.loadClickwrap()
            
        } catch {
            // If setup or fetching fails, update the UI state to show an error.
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
        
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
        
    /// Validates all user inputs using the computed properties and updates `errorMessage`.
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
        
        if mutableClickwrap.displayType == .inline {
            let requiredPolicies = mutableClickwrap.policies.filter(\.isRequired)
            for policy in requiredPolicies {
                if let index = mutableClickwrap.policies.firstIndex(where: { $0.id == policy.id }) {
                    mutableClickwrap.policies[index].isAccepted = true
                }
            }
            let autoAcceptedPolicies = requiredPolicies.map { p -> Policy in var mutablePolicy = p; mutablePolicy.isAccepted = true; return mutablePolicy }
            notifyManagerOfAcceptanceChanges(policies: autoAcceptedPolicies)
        }
        
        agreementUrlMap = Dictionary(
            uniqueKeysWithValues: mutableClickwrap.agreements.compactMap { agreement in
                guard let urlString = agreement.publicUrl, let url = URL(string: urlString) else { return nil }
                return (url, agreement.id)
            }
        )
        
        self.clickwrap = mutableClickwrap
        updateOverallAcceptanceState()
    }
    
    /// Recalculates and updates the `allRequiredAccepted` property.
    private func updateOverallAcceptanceState() {
        guard let currentPolicies = clickwrap?.policies else {
            self.allRequiredAccepted = false
            return
        }
        self.allRequiredAccepted = currentPolicies.filter(\.isRequired).allSatisfy(\.isAccepted)
    }
    
    /// Notifies the `SpotDraftManager` of changes to policy acceptance states.
    private func notifyManagerOfAcceptanceChanges(policies: [Policy]) {
        guard !policies.isEmpty else { return }
        Task { await spotDraftManager.acceptPolicies(policies) }
    }
}

extension RegisterViewModel: ClickwrapEventHandler {
    
    func didTogglePolicy(policyId: Int) {
        guard var currentClickwrap = clickwrap,
              let index = currentClickwrap.policies.firstIndex(where: { $0.id == policyId }) else { return }
        
        currentClickwrap.policies[index].isAccepted.toggle()
        self.clickwrap = currentClickwrap
        
        updateOverallAcceptanceState()
        notifyManagerOfAcceptanceChanges(policies: [currentClickwrap.policies[index]])
    }
    
    func didToggleAllRequiredPolicies() {
        guard var currentClickwrap = clickwrap, !currentClickwrap.policies.isEmpty else { return }
        
        let shouldAcceptAll = !allRequiredAccepted
        var updatedPolicies: [Policy] = []
        
        for i in currentClickwrap.policies.indices where currentClickwrap.policies[i].isRequired {
            currentClickwrap.policies[i].isAccepted = shouldAcceptAll
            updatedPolicies.append(currentClickwrap.policies[i])
        }
        
        self.clickwrap = currentClickwrap
        updateOverallAcceptanceState()
        notifyManagerOfAcceptanceChanges(policies: updatedPolicies)
    }
    
    func didViewAgreement(agreementId: Int, url: URL) {
        guard var currentClickwrap = clickwrap,
              let index = currentClickwrap.agreements.firstIndex(where: { $0.id == agreementId }) else { return }
        
        if !currentClickwrap.agreements[index].isViewed {
            currentClickwrap.agreements[index].isViewed = true
            self.clickwrap = currentClickwrap
            
            Task { await spotDraftManager.viewAgreement(agreementId: agreementId) }
        }
    }
}

extension RegisterViewModel: ClickwrapListener {
    
    func onReady(clickwrap: Clickwrap) {
        self.isLoading = false
        updateLocalState(from: clickwrap)
    }
    
    func onSubmitSuccessful(submissionPublicId: String?) {
        self.isLoading = false
        self.registrationSuccess = true
    }
    
    func onError(_ error: Error) {
        self.isLoading = false
        self.errorMessage = error.localizedDescription
    }
    
    func onAllRequiredAcceptedChange(allAccepted: Bool) {
        self.allRequiredAccepted = allAccepted
    }
    
    func onAcceptanceChange(policyId: Int, isAccepted: Bool) {
        // No action needed here for this demo's logic.
    }
}
