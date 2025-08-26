import SwiftUI

/**
 A view that is displayed upon successful user registration.
 
 This view serves as a confirmation screen, providing positive feedback to the user.
 It is presented modally and includes a dismiss action to return to the previous screen.
 */
struct WelcomeView: View {
    
    // MARK: - Properties
    
    /// The name of the user to be displayed in the welcome message.
    let userName: String
    
    /// A closure that is executed when the user taps the dismiss button.
    let onDismiss: () -> Void
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            successIcon
            
            welcomeText
            
            Spacer()
            
            dismissButton
        }
        .padding()
    }
    
    // MARK: - Private View Components
    
    /// The animated green checkmark icon indicating success.
    private var successIcon: some View {
        Image(systemName: "checkmark.circle.fill")
            .resizable()
            .scaledToFit()
            .frame(width: 120, height: 120)
            .foregroundColor(.green)
    }
    
    /// The main title and subtitle text for the welcome message.
    private var welcomeText: some View {
        VStack {
            Text("Welcome, \(userName)!")
                .font(.largeTitle.bold())
            
            Text("Your account has been created successfully.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    /// The button that allows the user to dismiss the view.
    private var dismissButton: some View {
        Button(action: onDismiss) {
            Text("Back to Login")
                .fontWeight(.semibold)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(12)
        }
        .padding(.horizontal)
    }
}
