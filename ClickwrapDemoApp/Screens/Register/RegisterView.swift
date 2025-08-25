import SwiftUI

/**
 The main registration view, responsible for displaying user input fields and the dynamic clickwrap UI.
 
 This view features a modern, clean design and provides a user-friendly validation experience.
 It is driven entirely by the state published from its `RegisterViewModel` and delegates all user
 actions to the view model to handle the underlying logic.
 */
struct RegisterView: View {
        
    @StateObject private var viewModel: RegisterViewModel
    @FocusState private var focusedField: Field?
    @Environment(\.dismiss) private var dismiss
    
    private enum Field: Hashable {
        case firstName, email, password
    }
        
    init(clickwrapId: String) {
        _viewModel = StateObject(wrappedValue: RegisterViewModel(clickwrapId: clickwrapId))
    }
        
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header
                
                VStack(spacing: 24) {
                    userInputFields
                    
                    // Conditionally display the error message view with an animation.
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
        .navigationTitle("Create Account") // LOCALIZED
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $viewModel.registrationSuccess) {
            WelcomeView(userName: viewModel.firstName) { dismiss() }
        }
        .onTapGesture {
            focusedField = nil
        }
    }
        
    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Create Your Account") // LOCALIZED
                .font(.largeTitle.weight(.bold))
            Text("Fill in the details below to get started.") // LOCALIZED
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 10)
    }
    
    private var userInputFields: some View {
        VStack(spacing: 16) {
            TextField("First Name", text: $viewModel.firstName) // LOCALIZED
                .styled()
                .textContentType(.name)
                .focused($focusedField, equals: .firstName)
                .submitLabel(.next)
                .onSubmit { focusedField = .email }

            TextField("Email Address", text: $viewModel.email) // LOCALIZED
                .styled()
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .textContentType(.emailAddress)
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }

            SecureField("Password", text: $viewModel.password) // LOCALIZED
                .styled()
                .textContentType(.newPassword)
                .focused($focusedField, equals: .password)
                .submitLabel(.done)
                .onSubmit { Task { await viewModel.registerUser() } }
        }
    }
    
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
        .transition(.opacity.animation(.easeInOut))
    }
    
    private var clickwrapSection: some View {
        Group {
            if viewModel.isLoading && viewModel.clickwrap == nil {
                ProgressView("Loading policies...") // LOCALIZED
                    .frame(maxWidth: .infinity, minHeight: 100)
            } else if let clickwrap = viewModel.clickwrap {
                // CORRECTED: Wrap the content view in a container that forces leading alignment.
                VStack {
                    clickwrapContentView(for: clickwrap)
                }
                .frame(maxWidth: .infinity, alignment: .leading) // This ensures the content aligns to the start.
                .environment(\.openURL, OpenURLAction { url in
                    if let agreementId = viewModel.agreementUrlMap[url] {
                        viewModel.didViewAgreement(agreementId: agreementId, url: url)
                    }
                    return .systemAction(url)
                })
            }
        }
    }
    
    private var createAccountButton: some View {
        Button(action: {
            focusedField = nil
            Task { await viewModel.registerUser() }
        }) {
            ZStack {
                if viewModel.isLoading && viewModel.clickwrap != nil {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Create Account") // LOCALIZED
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
    
    @ViewBuilder
    private func clickwrapContentView(for clickwrap: Clickwrap) -> some View {
        switch clickwrap.displayType {
        case .singleCheckbox:
            if let firstPolicy = clickwrap.policies.first {
                PolicyRow(
                    isChecked: viewModel.allRequiredAccepted,
                    text: firstPolicy.attributedString,
                    showCheckbox: true,
                    onTap: viewModel.didToggleAllRequiredPolicies
                )
            }
        case .multipleCheckboxes:
            VStack(alignment: .leading, spacing: 12) {
                ForEach(clickwrap.policies) { policy in
                    PolicyRow(
                        isChecked: policy.isAccepted,
                        text: policy.attributedString,
                        showCheckbox: true,
                        onTap: { viewModel.didTogglePolicy(policyId: policy.id) }
                    )
                }
            }
        case .inline:
            if let firstPolicy = clickwrap.policies.first {
                PolicyRow(
                    isChecked: true,
                    text: firstPolicy.attributedString,
                    showCheckbox: false,
                    onTap: {}
                )
            }
        case .unknown:
            Text("Unsupported clickwrap format.") // LOCALIZED
                .foregroundColor(.red)
        }
    }
}

// MARK: - Custom View Modifier for TextField Styling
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

private extension View {
    func styled() -> some View {
        self.modifier(StyledTextField())
    }
}
