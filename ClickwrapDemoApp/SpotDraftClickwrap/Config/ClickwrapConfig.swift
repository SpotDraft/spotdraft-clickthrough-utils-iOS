
import Foundation

/// A configuration object for initializing the SpotDraft util's clickwrap utility.
///
/// Use this struct to provide essential credentials and settings required by the
/// util. An instance of this class must be passed to the util's initialization method
/// (e.g., `SpotDraftManager.initialize()`) before any other clickwrap operations can be performed.
public struct ClickwrapConfig {
    /// The public identifier (UUID) of the clickwrap configuration, as obtained from your
    /// SpotDraft dashboard. This ID is crucial for fetching the correct clickwrap policies.
    let clickwrapId: String

    /// An optional unique identifier for your application or package. This can be used for
    /// internal tracking or to differentiate requests originating from various client applications
    /// (e.g., "com.app.myapp"). Defaults to `nil`.
    let packageId: String?

    /// The base URL for the SpotDraft API url. This specifies the server location
    /// the util will communicate with. Ensure this URL points to the correct SpotDraft environment.
    let baseURL: String

    /// The domain where the clickwrap is being rendered or integrated. This value is critical
    /// for generating specific authentication headers and ensuring proper Cross-Origin Resource
    /// Sharing (CORS) handling with the SpotDraft API. Defaults to `nil`.
    let domain: String?

    /// A boolean flag that enables or disables verbose logging within the SpotDraft util.
    /// When `true`, the util will output detailed logs that can be helpful for debugging
    /// integration issues. It is recommended to set this to `false` in production environments.
    /// Defaults to `false`.
    let enableLogging: Bool

    /// Initializes a new `ClickwrapConfig` instance.
    /// - Parameters:
    ///   - clickwrapId: The public identifier (UUID) of the clickwrap configuration.
    ///   - packageId: An optional unique identifier for your application or package.
    ///   - baseURL: The base URL for the SpotDraft API.
    ///   - domain: The domain where the clickwrap is being rendered or integrated.
    ///   - enableLogging: A boolean flag that enables or disables verbose logging.
    public init(clickwrapId: String, packageId: String? = nil, baseURL: String, domain: String? = nil, enableLogging: Bool = false) {
        self.clickwrapId = clickwrapId
        self.packageId = packageId
        self.baseURL = baseURL
        self.domain = domain
        self.enableLogging = enableLogging
    }
}
