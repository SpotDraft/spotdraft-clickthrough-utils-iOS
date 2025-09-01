import Foundation

/**
 A centralized container for constants used throughout the SpotDraft utility classes.
 
 This enum prevents the use of "magic strings" and hardcoded values by providing a single,
 organized source for API paths, HTTP headers, error messages, and default values.
 This improves maintainability and consistency.
 */
internal enum UtilsConstants {

    // MARK: - API Configuration
    internal enum API {
        static let publicAPIBasePath = "api/v2.1/public"
        static let clickwrapPathComponent = "/clickwrap/"
        static let executePathComponent = "/execute"
    }

    // MARK: - HTTP Headers
    internal enum Headers {
        static let acceptKey = "Accept"
        static let acceptValue = "application/json"
        static let contentTypeKey = "Content-Type"
        static let contentTypeValue = "application/json; charset=utf-8"
        static let userAgentKey = "User-Agent"
        static let userAgentValue = "SpotDraftUtils/iOS/1.0.0"
        static let clickwrapIdKey = "clickwrap-id"
        static let clickwrapDomainKey = "clickwrap-domain"
        static let originKey = "origin"
        static let refererKey = "referer"
    }
    
    // MARK: - Logging Messages
    internal enum Logging {
        static let utilsPrefix = "[SpotDraftUtils]"
        
        internal enum LogMessages {
            // General
            static let networkReachable = "Network reachability changed to:"
            
            // Networking
            static let requesting = "Requesting ->"
            static let requestHeaders = "Request Headers:"
            static let rawResponseBody = "Raw Response Body:"
            static let emptyResponseBody = "Raw Response Body: (Empty)"
            static let receivedResponse = "Received Response <- Status Code:"
            static let requestSucceeded = "Request successful and decoded to"
            static let decodingFailed = "Decoding failed:"
            static let networkRequestFailed = "Network request failed:"
            
            // Core Logic
            static let initializingUtils = "Initializing SpotDraft utils..."
            static let utilsInitialized = "SpotDraft utils initialized successfully for clickwrap ID:"
            static let submittingAcceptance = "Attempting to submit acceptance for user:"
            static let submissionSucceeded = "Acceptance submitted successfully. Submission ID:"
            static let anErrorOccurred = "An error occurred:"
        }
    }
    
    // MARK: - Internal Error Messages
    internal enum ErrorMessages {
        static let notInitialized = "SpotDraft utils have not been initialized. Please call SpotDraftManager.initialize() first."
        static let invalidConfig = "Invalid Utils Configuration:"
        static let networkUnavailable = "Network connection is unavailable. Please check your internet connection."
        static let networkError = "A network error occurred:"
        static let apiError = "The API returned an error (Status Code:"
        static let decodingError = "Failed to decode the server response:"
        static let invalidResponse = "The server returned an invalid response:"
        static let policiesNotAccepted = "All required policies must be accepted before submission."
        
        // --- Specific Validation Errors ---
        static let clickwrapIdEmpty = "clickwrapId must not be empty."
        static let userIdentifierEmpty = "UserIdentifier must not be empty."
        static let couldNotCreateURL = "Could not create final URL for the request."
        static let nonHttpResponse = "Received a non-HTTP response, which is not supported."
    }
    
    // MARK: - Default Values
    internal enum Defaults {
        static let policyTitle = "Agreement"
        static let policyDisplayTextPrefix = "I agree to "
    }
    
    // MARK: - Dispatch Queues
    internal enum Queues {
        static let networkMonitor = "com.spotdraft.utils.networkmonitor"
    }
}
