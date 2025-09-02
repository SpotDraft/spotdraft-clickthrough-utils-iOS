import SwiftUI

/**
 The main registration view, responsible for displaying user input fields and the dynamic clickwrap UI.

 This view is driven entirely by the state published from its `RegisterViewModel` and delegates all
 user actions to the view model to handle the underlying logic. It adapts its layout based on the
 `Clickwrap` data model it receives.
 */
struct RegisterView: View {

    // MARK: - Properties

    /// The ViewModel that manages the state and logic for this view.
    @StateObject private var viewModel: RegisterViewModel

    /// Tracks which text field is currently focused to manage the keyboard.
    @FocusState private var focusedField: Field?

    /// An environment value used to dismiss the view programmatically.
    @Environment(\.dismiss) private var dismiss

    /// An enumeration to identify the focusable text fields in the form.
    private enum Field: Hashable {
        case firstName, email, password
    }

    // MARK: - Initializer

    /**
     Initializes the view and its StateObject ViewModel.
     
     - Parameter clickwrapId: The unique identifier for the clickwrap configuration to be loaded.
     */
    init(clickwrapId: String) {
        _viewModel = StateObject(wrappedValue: RegisterViewModel(clickwrapId: clickwrapId))
    }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                VStack(spacing: 24) {
                    userInputFields
                    
                    // Conditionally displays an error message with an animation if `viewModel.errorMessage` is not nil.
                    if let error = viewModel.errorMessage {
                        errorMessageView(error)
                    }
                    
                    clickwrapSection
                }
                
                Spacer(minLength: 20)
                createAccountButton
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Create Account")
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $viewModel.registrationSuccess) {
            // Presents the WelcomeView modally upon successful registration.
            WelcomeView(userName: viewModel.firstName) { dismiss() }
        }
        .onTapGesture {
            // Dismisses the keyboard when the user taps outside of a text field.
            focusedField = nil
        }
    }
    
    // MARK: - Private View Components

    /// The title and subtitle section for the registration screen, providing context to the user.
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Create Your Account")
                .font(.largeTitle.weight(.bold))
            Text("Fill in the details below to get started.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 10)
    }

    /// Contains `TextField` and `SecureField` components for user data input (first name, email, password).
    private var userInputFields: some View {
        VStack(spacing: 16) {
            TextField("First Name", text: $viewModel.firstName)
                .styled() // Applies a custom view modifier for consistent visual styling.
                .textContentType(.name)
                .focused($focusedField, equals: .firstName)
                .submitLabel(.next)
                .onSubmit { focusedField = .email } // Moves focus to the next field on return.

            TextField("Email Address", text: $viewModel.email)
                .styled()
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .textContentType(.emailAddress)
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }

            SecureField("Password", text: $viewModel.password)
                .styled()
                .textContentType(.newPassword)
                .focused($focusedField, equals: .password)
                .submitLabel(.done)
                .onSubmit { Task { await viewModel.registerUser() } } // Triggers the registration process on return.
        }
    }

    /// A reusable view that displays a formatted error message, enhancing user feedback.
    /// - Parameter message: The string message to be displayed.
    private func errorMessageView(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title3)
                .foregroundColor(.red)
            
            Text(message)
                .font(.footnote.weight(.regular))
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding()
        .background(Color.red.opacity(0.15))
        .cornerRadius(12)
        .transition(.opacity.animation(.easeInOut)) // Animates the appearance/disappearance of the error message.
    }

    /// Displays either a loading indicator or the actual clickwrap policies based on the ViewModel's state.
    private var clickwrapSection: some View {
        Group {
            // Shows a loading indicator if clickwrap data is being fetched and not yet available.
            if viewModel.isLoading && viewModel.clickwrap == nil {
                ProgressView("Loading policies...")
                    .frame(maxWidth: .infinity, minHeight: 100)
            } else if let clickwrap = viewModel.clickwrap {
                VStack {
                    clickwrapContentView(for: clickwrap)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Intercepts URL open actions to track which agreements have been viewed.
                .environment(\.openURL, OpenURLAction { url in
                    if let agreementId = viewModel.agreementUrlMap[url] {
                        Task { await viewModel.spotDraftManager.markAgreementAsViewed(agreementId: agreementId, url: url) }
                    }
                    return .systemAction(url)
                })
            }
        }
    }

    /// The main submission button for the registration form.
    private var createAccountButton: some View {
        Button(action: {
            focusedField = nil // Dismisses the keyboard before action.
            Task { await viewModel.registerUser() } // Initiates user registration.
        }) {
            ZStack {
                // Shows a spinner inside the button during the submission process for user feedback.
                if viewModel.isLoading && viewModel.clickwrap != nil {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Create Account")
                        .fontWeight(.semibold)
                }
            }
            .foregroundColor(.white)
            .frame(height: 52)
            .frame(maxWidth: .infinity)
            .background(Color.accentColor)
            .cornerRadius(12)
            .shadow(color: .accentColor.opacity(0.4), radius: 8, y: 4)
        }
    }
    
    /**
     A view builder that dynamically renders the appropriate clickwrap UI based on the `displayType` property of the `Clickwrap` model.
     
     - Parameter clickwrap: The `Clickwrap` data model containing the policies and display configuration.
     - Returns: A view representing the required legal consent UI.
     */
    @ViewBuilder
    private func clickwrapContentView(for clickwrap: Clickwrap) -> some View {
        switch clickwrap.displayType {
        case .singleCheckbox:
            VStack(alignment: .leading, spacing: 12) {
                // Displays a single checkbox for each policy.
                ForEach(clickwrap.policies) { policy in
                    PolicyRow(
                        isChecked: policy.isAccepted,
                        text: policy.attributedString,
                        showCheckbox: true,
                        onTap: { Task { await viewModel.spotDraftManager.togglePolicyAcceptance(policyId: policy.id) } }
                    )
                }
            }
        case .multipleCheckboxes:
            VStack(alignment: .leading, spacing: 12) {
                // Displays individual checkboxes for each policy.
                ForEach(clickwrap.policies) { policy in
                    PolicyRow(
                        isChecked: policy.isAccepted,
                        text: policy.attributedString,
                        showCheckbox: true,
                        onTap: { Task { await viewModel.spotDraftManager.togglePolicyAcceptance(policyId: policy.id) } }
                    )
                }
            }
        case .inline:
            // For inline display, just show the policy text without a checkbox.
            if let firstPolicy = clickwrap.policies.first {
                PolicyRow(
                    isChecked: true, // Always considered accepted for inline.
                    text: firstPolicy.attributedString,
                    showCheckbox: false,
                    onTap: {} // No action needed as there's no checkbox to toggle.
                )
            }
        case .unknown:
            Text("Unsupported clickwrap format.")
                .foregroundColor(.red)
        }
    }
}

// MARK: - Custom View Modifier for TextField Styling

/// A `ViewModifier` that applies a consistent visual style to text fields for a uniform UI.
private struct StyledTextField: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color(.systemGray4), lineWidth: 1)
            )
    }
}

/// An extension to `View` to provide a convenient method for applying the `StyledTextField` modifier.
private extension View {
    func styled() -> some View {
        self.modifier(StyledTextField())
    }
}
