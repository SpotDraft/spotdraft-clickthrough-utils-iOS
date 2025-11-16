import SwiftUI

// MARK: - RegisterView

/// Provides the user interface for new user registration. It includes input fields for user
/// details, displays clickwrap policies for acceptance, and handles the registration process,
/// including navigation to the login screen upon success.
struct RegisterView: View {
    // MARK: - Properties
    
    /// The view model that manages the registration state and logic.
    @StateObject private var viewModel = RegisterViewModel()
    
    /// The view model for managing custom clickwrap configurations.
    @StateObject private var configViewModel = CustomConfigViewModel()
    
    /// A state variable to control the presentation of the custom configuration sheet.
    @State private var showConfigSheet = false
    
    /// A state variable to control the presentation of the web view for policy details.
    @State private var showWebView = false
    
    /// The URL of the policy to be displayed in the web view.
    @State private var webViewURL: String?
    
    /// A state variable to control navigation to the login screen.
    @State private var navigateToLogin = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background color
                Color(.systemBackground).ignoresSafeArea()
                
                // Scrollable content
                ScrollView {
                    VStack(alignment: .leading) {
                        Spacer().frame(height: 16)
                        
                        // Registration form fields
                        registrationForm
                        
                        Spacer().frame(height: 24)
                        
                        // Clickwrap policies
                        clickwrapSection
                        
                        Spacer().frame(height: 28)
                        
                        // Error message display
                        if let errorMessage = viewModel.errorMessage {
                            ErrorMessage(message: errorMessage)
                                .transition(.opacity)
                            Spacer().frame(height: 12)
                        }
                        
                        // Action buttons
                        actionButtons
                        
                        Spacer()
                    }
                    .padding(.horizontal, 20)
                }
                
                // Show a toast message on successful registration
                if viewModel.showToast {
                    toastOverlay
                }
            }
            .navigationTitle(Strings.createAccountTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Button to open the configuration sheet
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showConfigSheet = true }) {
                        Image(systemName: Strings.ellipsis)
                            .padding(10) // Add padding to increase tappable area
                            .contentShape(Rectangle()) // Make the entire padded area tappable
                    }
                }
            }
            .sheet(isPresented: $showConfigSheet, onDismiss: viewModel.reloadClickwrapConfig) {
                CustomConfigSheetView(isPresented: $showConfigSheet, viewModel: configViewModel)
            }
            .onAppear {
                viewModel.resetStates()
                setupConfigViewModel()
            }
            .onChange(of: viewModel.registrationSuccess) { _, newValue in
                if newValue {
                    navigateToLogin = true
                }
            }
            .navigationDestination(isPresented: $navigateToLogin) {
                LoginView().navigationBarBackButtonHidden(true)
            }
            .sheet(isPresented: $showWebView) {
                if let url = webViewURL {
                    WebViewScreen(url: url)
                }
            }
        }
    }
    
    // MARK: - Private Views
    
    /// The form containing input fields for registration.
    private var registrationForm: some View {
        VStack(spacing: 14) {
            EditTextField(
                placeholder: Strings.firstNamePlaceholder,
                text: $viewModel.firstName
            )
            
            EditTextField(
                placeholder: Strings.registerEmailAddressPlaceholder,
                text: $viewModel.email
            )
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            
            EditTextField(
                placeholder: Strings.registerPasswordFieldPlaceholder,
                text: $viewModel.password,
                isSecure: true
            )
        }
    }
    
    /// The section that displays the clickwrap policies.
    private var clickwrapSection: some View {
        VStack {
            if let clickwrap = viewModel.clickwrap {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(clickwrap.policies, id: \.id) { policy in
                        PolicyRow(
                            isChecked: policy.isAccepted,
                            policy: policy,
                            agreements: clickwrap.agreements,
                            displayType: clickwrap.displayType,
                            onToggle: { viewModel.togglePolicyAcceptance(policyId: policy.id) },
                            onAgreementClick: { agreementId, url in
                                viewModel.markAgreementAsViewed(agreementId: agreementId)
                                webViewURL = url
                                showWebView = true
                            }
                        )
                    }
                }
                .transition(.opacity)
            }
        }
    }
    
    /// The buttons for creating an account and navigating to the login screen.
    private var actionButtons: some View {
        VStack(spacing: 8) {
            Button(action: viewModel.validateAndRegister) {
                if viewModel.isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text(Strings.createAccountButton)
                }
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isLoading)
            
            Button(action: { navigateToLogin = true }) {
                Text(Strings.loginToYourAccountLink)
                    .underline()
                    .font(.system(size: 16))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
    }
    
    /// An overlay that displays a toast message.
    private var toastOverlay: some View {
        VStack {
            Spacer()
            ToastView(message: Strings.registrationSuccessToast)
        }
        .padding()
        .transition(.opacity)
    }
    
    // MARK: - Helper Methods
    
    /// Sets up the callback for the configuration view model.
    private func setupConfigViewModel() {
        configViewModel.onConfigSelected = { config in
            ConfigManager.shared.saveSelectedClickwrapConfig(
                clickwrapId: config.clickwrapId,
                domain: config.domain,
                baseURL: config.baseURL
            )
            showConfigSheet = false // Dismiss the sheet
        }
    }
}
