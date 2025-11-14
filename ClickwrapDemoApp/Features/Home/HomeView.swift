import SwiftUI

// MARK: - HomeView

/// The main view displayed after a user successfully logs in. It welcomes the user,
/// shows loading indicators during policy checks, and presents a re-acceptance
/// dialog if required.
struct HomeView: View {
    // MARK: - Properties
    
    /// The email address of the logged-in user.
    let email: String
    
    /// The view model that manages the state and logic of the home screen.
    @StateObject private var viewModel = HomeViewModel()
    
    /// The presentation mode environment variable for dismissing the view.
    @Environment(\.presentationMode) var presentationMode
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background color
                Color(.systemBackground).ignoresSafeArea()
                
                // Main content
                VStack(spacing: 16) {
                    Text("\(Strings.welcomeMessagePrefix)\(email)!")
                        .font(.headline)
                    
                    // Show either a loading indicator or a message
                    if viewModel.isLoading || viewModel.isCheckingPolicies {
                        loadingView
                    } else if let errorMessage = viewModel.errorMessage {
                        ErrorMessage(message: errorMessage)
                            .transition(.opacity)
                    } else if let message = viewModel.policyCheckMessage {
                        messageView(message)
                    }
                }
                .padding()
                
                // Show the re-acceptance dialog when needed
                if viewModel.showReAcceptanceDialog {
                    ReAcceptanceDialogView(viewModel: viewModel, email: email)
                }
            }
            .navigationTitle(Strings.homeScreenTitle)
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                // Custom back button
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { presentationMode.wrappedValue.dismiss() }) {
                        Image(systemName: Strings.arrowBackward)
                    }
                }
            }
            .onAppear {
                // Check for policy re-acceptance when the view appears
                viewModel.checkForPolicyReAcceptance(userIdentifier: email)
            }
        }
    }
    
    // MARK: - Private Views
    
    /// A view that displays a progress indicator and a loading message.
    private var loadingView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
            Text(viewModel.policyCheckMessage ?? Strings.loadingMessage)
                .font(.body)
                .foregroundColor(.secondary)
        }
    }
    
    /// A view that displays a message to the user.
    /// - Parameter message: The message to be displayed.
    private func messageView(_ message: String) -> some View {
        Text(message)
            .font(.body)
            .multilineTextAlignment(.center)
    }
}