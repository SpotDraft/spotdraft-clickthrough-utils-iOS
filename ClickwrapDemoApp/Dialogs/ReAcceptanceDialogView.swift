import SwiftUI

// MARK: - ReAcceptanceDialogView

/// A SwiftUI view that presents a modal dialog to the user when re-acceptance of updated
/// policies is required. It displays a list of policies, allows the user to review and accept them,
/// and handles the submission of the re-acceptance. The dialog is presented with a dimmed
/// background and can be dismissed by tapping outside of it.
struct ReAcceptanceDialogView: View {
    // MARK: - Properties
    
    /// The view model that manages the state and actions for policy re-acceptance.
    @ObservedObject var viewModel: HomeViewModel
    
    /// The email of the user for whom policy re-acceptance is being requested.
    let email: String
    
    /// A state variable to control the presentation of the web view for viewing policy details.
    @State private var showWebView = false
    
    /// The URL of the policy to be displayed in the web view.
    @State private var webViewURL: String?
    
    // MARK: - Body
    
    var body: some View {
        ZStack {
            // Dimmed background that dismisses the dialog on tap
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    viewModel.showReAcceptanceDialog = false
                }
            
            // The main dialog content
            dialogContent
        }
        .transition(.opacity.combined(with: .scale(scale: 0.95)))
        .sheet(isPresented: $showWebView) {
            if let url = webViewURL {
                WebViewScreen(url: url)
            }
        }
    }
    
    // MARK: - Private Views
    
    /// The main content of the dialog, including the title, policies, and action button.
    private var dialogContent: some View {
        VStack(spacing: 0) {
            // Dialog title
            Text(Strings.reAcceptanceDialogTitle)
                .font(.headline)
                .padding(.top, 20)
                .padding(.horizontal)
            
            // Scrollable list of policies
            ScrollView {
                policyList
                    .padding()
            }
            .fixedSize(horizontal: false, vertical: true)
            
            Divider()
            
            // Action button to submit re-acceptance
            submitButton
        }
        .background(Color(.systemBackground))
        .cornerRadius(14)
        .shadow(radius: 10)
        .padding(.horizontal, 40)
        .frame(maxWidth: 500) // Max width for iPad
        .fixedSize(horizontal: false, vertical: true)
    }
    
    /// The list of policies that require re-acceptance.
    private var policyList: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(Strings.reAcceptanceDialogMessage)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.bottom, 8)
            
            if let clickwrap = viewModel.dialogClickwrap {
                ForEach(clickwrap.policies, id: \.id) { policy in
                    PolicyRow(
                        isChecked: policy.isAccepted,
                        policy: policy,
                        agreements: clickwrap.agreements,
                        displayType: clickwrap.displayType,
                        onToggle: { viewModel.togglePolicyAcceptanceInDialog(policyId: policy.id) },
                        onAgreementClick: { agreementId, url in
                            viewModel.markAgreementAsViewedInDialog(agreementId: agreementId)
                            webViewURL = url
                            showWebView = true
                        }
                    )
                }
            }
            
            if let errorMessage = viewModel.errorMessage {
                ErrorMessage(message: errorMessage)
            }
        }
    }
    
    /// The button for submitting the policy re-acceptance.
    private var submitButton: some View {
        Button(action: {
            viewModel.submitReAcceptance(userIdentifier: email)
        }) {
            ZStack {
                // Show a progress view while loading
                ProgressView()
                    .tint(.white)
                    .opacity(viewModel.isLoading ? 1 : 0)
                
                // Show the button text when not loading
                Text(Strings.reAcceptanceDialogConfirm)
                    .font(.headline)
                    .foregroundColor(.white)
                    .opacity(viewModel.isLoading ? 0 : 1)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.blue)
    }
}