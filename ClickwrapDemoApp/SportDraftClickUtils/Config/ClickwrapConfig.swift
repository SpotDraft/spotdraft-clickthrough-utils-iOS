import Foundation

/**
 A configuration object for initializing the SpotDraft utility classes.
 
 Use this struct to provide your API credentials and settings to the
 `SpotDraftManager.initialize(config:)` method.
 */
public struct ClickwrapConfig {
        
    /// The public clickwrap UUID obtained from your SpotDraft dashboard.
    public let clickwrapId: String
    
    /// An optional unique identifier for your application or package (e.g., "com.mycompany.myapp").
    public let packageId: String?
    
    /// The base URL for the SpotDraft API.
    public let baseURL: URL
    
    /// The domain where the clickwrap is being rendered. This is used for critical authentication headers.
    public let domain: String?
    
    /// A dictionary of extra HTTP headers to be included in all API requests.
    public let extraHeaders: [String: String]?
    
    /// A Boolean value that enables or disables verbose logging for debugging purposes.
    public let enableLogging: Bool
    
    /**
     Initializes a new configuration object with the specified settings.
     
     - Parameters:
       - clickwrapId: The public clickwrap UUID from your SpotDraft dashboard.
       - packageId: An optional unique identifier for your application.
       - baseURL: The base URL for the SpotDraft API.
       - domain: The domain where the clickwrap is rendered.
       - extraHeaders: Optional extra HTTP headers for all requests.
       - enableLogging: Set to `true` to enable verbose debug logging.
     */
    public init(
        clickwrapId: String,
        packageId: String? = nil,
        baseURL: URL,
        domain: String? = nil,
        extraHeaders: [String: String]? = nil,
        enableLogging: Bool = false
    ) {
        self.clickwrapId = clickwrapId
        self.packageId = packageId
        self.baseURL = baseURL
        self.domain = domain
        self.extraHeaders = extraHeaders
        self.enableLogging = enableLogging
    }
}
