import Foundation

struct Strings {
    // MARK: - General
    static let ok = "OK"
    static let cancel = "Cancel"
    static let error = "Error"
    static let success = "Success"
    static let loading = "Loading..."

    // MARK: - Login
    static let loginTitle = "Login"
    static let emailPlaceholder = "Email"
    static let passwordPlaceholder = "Password"
    static let forgotPassword = "Forgot Password?"
    static let dontHaveAccount = "Don't have an account?"
    static let signUp = "Sign Up"

    // MARK: - Register
    static let registerTitle = "Register"
    static let confirmPasswordPlaceholder = "Confirm Password"
    static let alreadyHaveAccount = "Already have an account?"
    static let signIn = "Sign In"

    // MARK: - Home
    static let homeTitle = "Home"
    static let addConfig = "Add Config"
    static let noConfigAdded = "No Clickwrap Config Added"
    static let addYourFirstConfig = "Add your first Clickwrap config to get started."

    // MARK: - Clickwrap Config
    static let addClickwrapConfigTitle = "Add Clickwrap Config"
    static let configNamePlaceholder = "Config Name"
    static let accessKeyPlaceholder = "Access Key"
    static let secretKeyPlaceholder = "Secret Key"
    static let groupIDPlaceholder = "Group ID"
    static let saveConfig = "Save Config"
    static let customConfigTitle = "Custom Config"
    static let selectCluster = "Select Cluster"

    // MARK: - Agreement Detail
    static let agreementDetailTitle = "Agreement Details"
    static let policyName = "Policy Name"
    static let policyVersion = "Policy Version"
    static let consentStatus = "Consent Status"
    static let acceptedAt = "Accepted At"
    static let reAccept = "Re-Accept"

    // MARK: - Components
    static let cluster = "Cluster"
    static let noSavedConfigurations = "No saved configurations yet."
    static let fontFamilySystem = "font-family: -apple-system, sans-serif;"
    static let fontSizePx = "px;"
    static let color = "color: "
    static let defaultHexColor = "#000000"
    static let agreementScheme = "agreement://"
    static let openURL = "Open URL"

    // MARK: - SF Symbols
    static let checkmarkSquareFill = "checkmark.square.fill"
    static let square = "square"
    static let exclamationmarkTriangleFill = "exclamationmark.triangle.fill"
    static let checkmarkCircleFill = "checkmark.circle.fill"
    static let chevronRight = "chevron.right"
    static let xmarkCircleFill = "xmark.circle.fill"

    // MARK: - Clickwrap Config View
    static let customConfigurationTitle = "Custom Configuration"
    static let customConfigurationDescription = "Select or manage your clickwrap configurations"
    static let defaultConfigurationsSection = "Default Configurations"
    static let customConfigurationsSection = "Custom Configurations"
    static let deleteButton = "Delete"
    static let editButton = "Edit"
    static let addConfigButton = "Add Config"
    static let singleCheckboxTitle = "Single Checkbox"
    static let singleCheckboxSubtitle = "For a summarized agreement"
    static let multipleCheckboxTitle = "Multiple Checkbox"
    static let multipleCheckboxSubtitle = "For multiple policies or consents"
    static let inlineLayoutTitle = "Inline Layout"
    static let inlineLayoutSubtitle = "For agreements embedded in text"
    static let addButton = "Add"
    static let addClickwrapConfigurationTitle = "Add Clickwrap Configuration"
    static let editClickwrapConfigurationTitle = "Edit Clickwrap Configuration"
    static let configurationNamePlaceholder = "Configuration Name"
    static let clickwrapIdPlaceholder = "Clickwrap ID"
    static let domainPlaceholder = "Domain"
    static let baseURLPlaceholder = "Base URL"
    static let cancelButton = "Cancel"
    static let saveButton = "Save"

    // MARK: - Validation Errors
    static let validationErrorTitle = "Validation Error"
    static let configNameEmptyError = "Configuration name cannot be empty."
    static let clickwrapIdEmptyError = "Clickwrap ID cannot be empty."
    static let domainEmptyError = "Domain cannot be empty."

    // MARK: - Clusters
    static let usCluster = "US"
    static let euCluster = "EU"
    static let meCluster = "ME"
    static let inCluster = "IN"
    static let inDevCluster = "IN_DEV"

    // MARK: - SF Symbols
    static let trash = "trash"
    static let pencil = "pencil"
    static let plusCircleFill = "plus.circle.fill"

    // MARK: - Home View
    static let welcomeMessagePrefix = "Welcome, "
    static let loadingMessage = "Loading..."
    static let homeScreenTitle = "Home Screen"


    // MARK: - Home View Model Messages
    static let policyReacceptanceRequired = "Policy re-acceptance is required."
    static let olderVersionAccepted = "Older version accepted."
    static let allPoliciesUpToDate = "All policies are up-to-date."
    static let policiesReacceptedSuccessfully = "Policies re-accepted successfully."
    static let checkingPolicyUpdate = "Checking updated policy, please wait..."
    static let userSessionMissing = "User session or clickwrap data is missing."
    static let acceptAllPoliciesToContinue = "Please accept all policies to continue."

    // MARK: - Log Messages
    static let homeViewModelPolicyReacceptanceRequiredLog = "HomeViewModel: Policy re-acceptance required: "
    static let homeViewModelNoPolicyReacceptanceRequiredLog = "HomeViewModel: No policy re-acceptance required."
    static let homeViewModelErrorCheckingPolicyReacceptanceLog = "HomeViewModel: Error checking for policy re-acceptance: "
    static let homeViewModelErrorFromClickwrapListenerLog = "HomeViewModel: Error from ClickwrapListener: "

    // MARK: - Login View Model Errors
    static let emailPasswordEmptyError = "Email and password cannot be empty."

    // MARK: - User Defaults Keys
    static let userDefaultsClickwrapId = "clickwrapId"
    static let userDefaultsDomain = "domain"
    static let userDefaultsBaseURL = "baseURL"

    // MARK: - Register View Model Errors
    static let missingClickwrapConfigurationError = "Error: Missing Clickwrap Configuration"
    static let firstNameEmptyError = "First name cannot be empty."
    static let invalidEmailAddressError = "Invalid email address."
    static let passwordLengthError = "Password must be at least 6 characters long."
    static let acceptAllPoliciesError = "You must accept all policies to continue."

    // MARK: - Regex Patterns
    static let emailRegexPattern = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"

    // MARK: - Register View
    static let firstNamePlaceholder = "First Name"
    static let registerEmailAddressPlaceholder = "Email Address"
    static let registerPasswordFieldPlaceholder = "Password"
    static let createAccountButton = "Create Account"
    static let loginToYourAccountLink = "Login to your account"
    static let registrationSuccessToast = "Registration Successfully"
    static let createAccountTitle = "Create Account"

    // MARK: - SF Symbols
    static let ellipsis = "ellipsis"

    // MARK: - Login View
    static let loginToYourAccount = "Login to your account"
    static let emailAddressPlaceholder = "Email Address"
    static let passwordFieldPlaceholder = "Password"
    static let loginButton = "Login"

    // MARK: - SF Symbols
    static let arrowBackward = "arrow.backward"
    static let xmark = "xmark"


    // MARK: - Re-Acceptance Dialog
    static let reAcceptanceDialogTitle = "Policy Re-acceptance Required"
    static let reAcceptanceDialogMessage = "Please review and accept the updated policies."
    static let reAcceptanceDialogConfirm = "Accept Policies"

    // MARK: - Toast Messages
    static let configSavedSuccessfully = "Config saved successfully!"
    static let configSaveFailed = "Failed to save config."
    static let reAcceptanceSuccess = "Policy re-accepted successfully!"
    static let reAcceptanceFailed = "Failed to re-accept policy."
    static let loginSuccess = "Login successful!"
    static let loginFailed = "Login failed."
    static let registerSuccess = "Registration successful!"
    static let registerFailed = "Registration failed."

    // MARK: - Error Messages
    static let genericErrorMessage = "Something went wrong. Please try again."
    static let invalidEmailPassword = "Invalid email or password."
    static let passwordsDoNotMatch = "Passwords do not match."
    static let fieldsCannotBeEmpty = "All fields must be filled."
    static let invalidConfigDetails = "Invalid config details."
    static let networkError = "Network error. Please check your connection."
    static let unknownError = "An unknown error occurred."
}
