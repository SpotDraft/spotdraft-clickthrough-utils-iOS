import Foundation
import Combine

// MARK: - LoginViewModel

/// Manages the state and logic for the user login process. It handles user input for
/// email and password, performs validation, and simulates a login attempt.
class LoginViewModel: ObservableObject {
    // MARK: - Published Properties
    
    /// The user's email input.
    @Published var email = ""
    
    /// The user's password input.
    @Published var password = ""
    
    /// Indicates whether a login operation is in progress.
    @Published var isLoading = false
    
    /// An optional error message to be displayed to the user.
    @Published var errorMessage: String?
    
    /// A boolean indicating if the login was successful, used to trigger navigation.
    @Published var loginSuccess = false
    
    // MARK: - Public Methods
    
    /// Updates the email property and clears any existing error messages.
    /// - Parameter newEmail: The new email string from the input field.
    func onEmailChange(newEmail: String) {
        email = newEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        errorMessage = nil
    }
    
    /// Updates the password property and clears any existing error messages.
    /// - Parameter newPassword: The new password string from the input field.
    func onPasswordChange(newPassword: String) {
        password = newPassword
        errorMessage = nil
    }
    
    /// Initiates the login process, performing validation and simulating a network request.
    func login() {
        guard validateInputs() else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        loginSuccess = false
        
        // Simulate a network request with a delay.
        // In a real application, this would be an actual network call.
        // On successful login, update the state.
        self.loginSuccess = true
        self.isLoading = false
    }
    
    /// Resets all published properties to their initial state.
    func resetStates() {
        email = ""
        password = ""
        isLoading = false
        errorMessage = nil
        loginSuccess = false
    }
    
    // MARK: - Private Helper Methods
    
    /// Validates the user's email and password.
    /// - Returns: `true` if the inputs are valid, otherwise `false`.
    private func validateInputs() -> Bool {
        if email.isEmpty || password.isEmpty {
            errorMessage = Strings.emailPasswordEmptyError
            return false
        }
        
        if !isValidEmail(email) {
            errorMessage = Strings.invalidEmailAddressError
            return false
        }
        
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