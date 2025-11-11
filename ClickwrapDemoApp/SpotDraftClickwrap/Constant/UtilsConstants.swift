import Foundation

/// Centralized constants used across the SpotDraft Clickwrap Utility.
///
/// This enum provides all key constants in one place for:
/// - API paths and configuration
/// - HTTP headers
/// - Logging and error messages
/// - Default values and placeholders
///
/// Keeping them here ensures consistency, maintainability, and readability.
internal enum UtilsConstants {

    // MARK: - API Configuration
    /// Constants related to API endpoints and path components.
    enum API {
        /// The path component for clickwrap-related API calls.
        static let clickwrapPathComponent = "/clickwrap/"
        /// The path component for executing clickwrap actions.
        static let executePathComponent = "/execute"
        /// The path component for checking consent status.
        static let consentStatusPathComponent = "/consent_status"
    }

    // MARK: - General Utility Constants
    /// General utility constants used throughout the Utility.
    enum General {
        /// Default value for `versionId` if it is `nil`.
        static let defaultVersionIdIfNull = 0
        /// String representation for "Not Applicable" submission ID.
        static let submissionIdNA = "N/A"
        /// Separator used for joining agreement titles.
        static let agreementTitleSeparator = ", "
        /// An empty string constant.
        static let emptyString = ""
        /// Display type for a single checkbox UI.
        static let displayTypeSingleCheckbox = "SINGLE_CHECKBOX"
        /// Display type for multiple checkbox UI.
        static let displayTypeMultipleCheckbox = "MULTIPLE_CHECKBOX"
        /// Display type for inline embedded agreements.
        static let displayTypeInline = "INLINE"
        /// Display type for unknown or unhandled display types.
        static let displayTypeUnknown = "UNKNOWN"
    }

    // MARK: - HTTP Headers
    /// Constants for HTTP header keys and values.
    enum Headers {
        /// HTTP "Accept" header key.
        static let acceptKey = "Accept"
        /// HTTP "Accept" header value for JSON.
        static let acceptValue = "application/json"
        /// Client platform identifier for iOS.
        static let ios = "ios" // Platform-specific, retaining
        /// HTTP "Content-Type" header value for JSON.
        static let contentTypeJsonValue = "application/json"
        /// Custom header key for clickwrap ID.
        static let clickwrapIdKey = "clickwrap-id"
        /// Custom header key for package ID.
        static let packageId = "package-id"
        /// Custom header key for client platform.
        static let clientPlatform = "client-platform"
        /// Custom header key for clickwrap domain.
        static let clickwrapDomainKey = "clickwrap-domain"
        /// HTTP "Origin" header key.
        static let originKey = "origin"
    }

    // MARK: - Logging
    /// Constants related to logging format and levels.
    enum Logging {
        /// Prefix for all Utility log messages.
        static let utilsPrefix = "[SpotDraftUtils]"
        /// Log level for debug messages.
        static let logLevelDebug = "DEBUG"
        /// Log level for informational messages.
        static let logLevelInfo = "INFO"
        /// Log level for warning messages.
        static let logLevelWarn = "WARN"
        /// Log level for error messages.
        static let logLevelError = "ERROR"
        /// Separator used within log messages.
        static let logMessageSeparator = " "
        /// String representation for `nil` in log messages.
        static let logNullMessage = "nil" // Consistent with Swift's nil
        /// Format string for log messages.
        static let logFormat = "[%@] %@ [%@] %@" // Updated for Swift string formatting
    }

    // MARK: - Log Core Messages
    /// Specific log messages used by core Utility components (Service, Manager, Repository).
    enum LogCore {
        // --- Service Logs ---
        /// Log message for clearing clickwrap data.
        static let clickwrapServiceClearData = "ClickwrapService: Clear clickwrap data."
        /// Log message for clickwrap loaded policies.
        static let serviceClickwrapLoadedPolicies = "Service: Clickwrap loaded with %d policies."
        /// Log message for loading clickwrap configuration.
        static let clickwrapServiceLoadClickwrap = "ClickwrapService: Loading clickwrap configuration."
        /// Log message for submitting acceptance.
        static let clickwrapServiceSubmittingAcceptance = "ClickwrapService: Submitting acceptance for user %@."
        /// Log message for toggling policy acceptance.
        static let clickwrapServiceToggleAcceptance = "ClickwrapService: Toggling acceptance for policy ID: %d."
        /// Log message for marking agreement as viewed.
        static let clickwrapServiceMarkAgreementViewed = "ClickwrapService: Marking agreement %d as viewed."
        /// Log message for validating all policies accepted.
        static let clickwrapServiceValidateAllAccepted = "ClickwrapService: Validating all policies accepted."
        /// Log message for returning current clickwrap.
        static let clickwrapServiceReturnClickwrap = "ClickwrapService: Returning current clickwrap."
        /// Log message for checking consent status.
        static let clickwrapServiceCheckConsentStatus = "ClickwrapService: Checking consent status for user: %@, clickwrap: %@."
        /// Log message for inline display type auto-acceptance.
        static let serviceInlineAutoAccept = "ClickwrapService: Display type is INLINE, automatically accepting all policies."
        /// Log message for failed submission attempt due to unaccepted policies.
        static let serviceSubmissionAttemptFail = "ClickwrapService: Submission attempted, but not all policies are accepted."
        /// Log message for updated acceptance states.
        static let serviceUpdatedAcceptance = "ClickwrapService: Updated acceptance states for %d policies."
        /// Log message for agreement marked as viewed.
        static let serviceAgreementViewed = "ClickwrapService: Agreement %d marked as viewed."
        /// Log message for failed toggle acceptance due to no clickwrap loaded.
        static let serviceToggleFailNoClickwrap = "ClickwrapService: Attempted to toggle acceptance but no clickwrap is loaded."
        /// Log message for single checkbox mode toggle.
        static let serviceSingleCheckboxToggle = "ClickwrapService: Single checkbox mode. Setting all policies to accepted: %s."
        /// Log message for toggling a specific policy.
        static let serviceTogglePolicy = "ClickwrapService: Toggling policy %d from %@ to %@."
        /// Log message for toggle acceptance not supported for a display type.
        static let serviceToggleNotSupported = "ClickwrapService: Toggle acceptance not supported for display type %@."
        /// Error message when API response contains no agreements.
        static let errorMessageNoAgreements = "API response did not contain any agreements."

        // --- Mapper Logs ---
        /// Log message for starting ClickwrapResponseModel mapping.
        static let mapperStartMapping = "ClickwrapMapper: Starting mapping of ClickwrapResponseModel."
        /// Log message for mapped agreements count.
        static let mapperMappedAgreements = "ClickwrapMapper: Mapped %d agreements."
        /// Log message for mapped policies count.
        static let mapperMappedPolicies = "ClickwrapMapper: Mapped %d policies."
        /// Log message for determined display type.
        static let mapperDeterminedDisplayType = "ClickwrapMapper: Determined display type as %@."
        /// Log message for finished clickwrap mapping.
        static let mapperFinishedMapping = "ClickwrapMapper: Finished mapping for clickwrap ID %@."

        // --- Manager Logs ---
        /// Log message for manager initialization.
        static let managerInitializing = "SpotDraftManager: Initializing..."
        /// Log message for manager initialized with clickwrap ID.
        static let managerInitializedWithClickwrapId = "SpotDraftManager: Initialized with clickwrapId %@."
        /// Log message for loading clickwrap asynchronously.
        static let managerLoadingClickwrap = "SpotDraftManager: Loading clickwrap asynchronously."
        /// Log message for toggling policy acceptance.
        static let managerTogglePolicy = "SpotDraftManager: Toggling policy acceptance for ID: %d."
        /// Log message for marking agreement as viewed.
        static let managerMarkAgreementViewed = "SpotDraftManager: Marking agreement viewed for ID: %d."
        /// Log message for submitting acceptance.
        static let managerSubmittingAcceptance = "SpotDraftManager: Submitting acceptance for user: %@."
        /// Log message for retrieving current clickwrap.
        static let managerGetClickwrap = "SpotDraftManager: Retrieving current clickwrap."
        /// Log message for checking if all policies are accepted.
        static let managerCheckAllAccepted = "SpotDraftManager: Checking if all policies are accepted."
        /// Log message for notifying listener of error.
        static let managerNotifyingError = "SpotDraftManager: Notifying listener of error."
        /// Log message for manager shutting down.
        static let managerShuttingDown = "SpotDraftManager: Shutting down."
        /// Log message for checking for policy re-acceptance.
        static let managerCheckReacceptance = "SpotDraftManager: Checking for policy re-acceptance for user: %@."
        /// Log message for listener set.
        static let managerListenerSet = "SpotDraftManager: ClickwrapListener set."
        /// Log message for shutdown complete.
        static let managerShutdownComplete = "SpotDraftManager: Shutting complete."
        /// Log message for toggle acceptance not supported.
        static let managerToggleNotSupported = "SpotDraftManager: Toggle acceptance not supported for current display type or no clickwrap loaded."

        // --- Tags ---
        /// Tag for network client logs.
        static let tagNetworkClient = "NetworkClient"
        /// Tag for clickwrap repository logs.
        static let tagClickwrapRepo = "ClickwrapRepository"

        // --- Logging Format ---
        /// Date format for log timestamps.
        static let logDateFormat = "HH:mm:ss.SSS"

        /// Error message for empty clickwrap ID during manager initialization.
        static let managerClickwrapIdEmptyError = "clickwrapId cannot be empty"

        // --- Info Messages ---
        /// Info message for requesting an API endpoint.
        static let infoRequesting = "Requesting: %@ %@"
        /// Info message for successful API request.
        static let infoRequestSuccess = "Request Succeeded: %@ %@ - Status: %d"
        /// Info message for fetching clickwrap data.
        static let infoFetchingClickwrap = "Repository: Fetching clickwrap data for ID: %@..."
        /// Info message for successfully fetched and mapped policies.
        static let infoFetchedAndMappedPolicies = "Repository: Successfully fetched and mapped %d policies for clickwrap ID: %@."
        /// Info message for preparing submission.
        static let infoPreparingSubmission = "Repository: Preparing to submit acceptance for user: %@..."
        /// Info message for submission payload details.
        static let infoSubmissionPayloadDetails = "Repository: Submission payload details (policyId -> hasClicked): %@."
        /// Info message for successful acceptance submission.
        static let infoAcceptanceSubmittedSuccess = "Repository: Acceptance submitted successfully for user %@. Submission ID: %@."
        /// Info message when API response for clickwrap contains no agreements.
        static let repoNoAgreements = "API response for clickwrap %@ contained no agreements."

        // --- Additional Errors ---
        /// Error message for failed clickwrap data fetch.
        static let errorFetchClickwrapFailed = "Failed to fetch clickwrap data"
        /// Error message for failed acceptance submission.
        static let errorSubmitAcceptanceFailed = "Failed to submit acceptance for user"
    }

    // MARK: - Error Messages
    /// Standard error messages used throughout the Utility.
    enum ErrorMessages {
        /// Error message when the Utility has not been initialized.
        static let notInitialized = "SpotDraft utils have not been initialized. Please call SpotDraftManager.initialize() first."
        /// Prefix for invalid configuration error messages.
        static let invalidConfig = "Invalid Utils Configuration:"
        /// Prefix for network error messages.
        static let networkError = "A network error occurred:"
        /// Prefix for API error messages.
        static let apiError = "The API returned an error (Status Code:"
        /// Error message for decoding failures.
        static let decodingError = "Failed to decode the server response:"
        /// Error message for invalid server responses.
        static let invalidResponse = "The server returned an invalid response:"
        /// Error message when not all policies are accepted before submission.
        static let policiesNotAccepted = "All required policies must be accepted before submission."
        /// Error message for network unavailability.
        static let errorNetworkUnavailable = "Network unavailable."
        /// Error message for failed network requests.
        static let errorRequestFailed = "Request failed."
        /// String representation for an empty body.
        static let emptyBody = "empty"
        /// Error message when `SpotDraftManager` has not been initialized.
        static let managerNotInitialized = "SpotDraftManager has not been initialized. Call initialize() first."
        /// Error message when application context is `nil` during initialization.
        static let managerNullContext = "Application context was nil after assignment during initialization." // Consistent with Swift's nil
        /// Generic unknown error message.
        static let unknownError = "Unknown error"
        /// Error message for network unavailability.
        static let networkUnavailable = "Network unavailable"
    }

    // MARK: - Defaults
    /// Default values used within the Utility.
    enum Defaults {
        /// Default title for a policy/agreement.
        static let policyTitle = "Agreement"
    }

    // MARK: - Placeholders
    /// Placeholders used in text/HTML templating.
    enum Placeholders {
        /// Placeholder for a list of agreements.
        static let agreementList = "{#agreement_list#}"
        /// Prefix for individual agreement ID placeholders.
        static let agreementIdPrefix = "{#agreement_"
        /// Suffix for individual agreement ID placeholders.
        static let agreementIdSuffix = "#}"
    }
}
