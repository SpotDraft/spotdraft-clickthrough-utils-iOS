import SwiftUI

// MARK: - LoginView

/// Provides the user interface for logging into the application. It includes input fields
/// for email and password, a login button, and handles navigation to the home screen
/// upon successful authentication.
struct LoginView: View {
    // MARK: - Properties
    
    /// The view model that manages the login state and logic.
    @StateObject private var viewModel = LoginViewModel()
    
    /// The presentation mode environment variable for dismissing the view.
    @Environment(\.presentationMode) var presentationMode
    
    /// A state variable to control navigation to the home screen.
    @State private var navigateToHome = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background color
                Color(.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Login form with input fields and button
                    loginForm
                    
                    Spacer()
                }
            }
            .navigationTitle(Strings.loginToYourAccount)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color(.systemGray6), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: Strings.arrowBackward)
                            .foregroundColor(Color(.label))
                    }
                }
            }
            .onDisappear(perform: viewModel.resetStates)
            .onChange(of: viewModel.loginSuccess) { oldValue, newValue in
                if newValue {
                    navigateToHome = true
                    viewModel.loginSuccess = false // Reset the trigger
                }
            }
            .navigationDestination(isPresented: $navigateToHome) {
                HomeView(email: viewModel.email)
            }
        }
    }
    
    // MARK: - Private Views
    
    /// The login form, containing email and password fields, an error message area, and the login button.
    private var loginForm: some View {
        VStack(alignment: .leading) {
            Spacer().frame(height: 32)
            
            // Email input field
            EditTextField(
                placeholder: Strings.emailAddressPlaceholder,
                text: $viewModel.email
            )
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .onChange(of: viewModel.email) { _, newValue in
                viewModel.onEmailChange(newEmail: newValue)
            }
            
            Spacer().frame(height: 14)
            
            // Password input field
            EditTextField(
                placeholder: Strings.passwordFieldPlaceholder,
                text: $viewModel.password,
                isSecure: true
            )
            .onChange(of: viewModel.password) { _, newValue in
                viewModel.onPasswordChange(newPassword: newValue)
            }
            
            Spacer().frame(height: 24)
            
            // Error message display
            if let errorMessage = viewModel.errorMessage {
                ErrorMessage(message: errorMessage)
                Spacer().frame(height: 12)
            }
            
            // Login button
            Button(action: viewModel.login) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(Strings.loginButton)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isLoading)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}