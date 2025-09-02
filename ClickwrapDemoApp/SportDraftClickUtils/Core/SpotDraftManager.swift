import Foundation

/**
 The main public-facing singleton for interacting with the SpotDraft utility classes.
 
 Use `SpotDraftManager.shared` to initialize the utility, load clickwrap configurations,
 handle user interactions, and submit acceptance data. This class is an `actor`
 to ensure thread-safe access to its underlying service and state.
 */
public actor SpotDraftManager {
    
    /// The shared singleton instance of the SpotDraftManager.
    public static let shared = SpotDraftManager()
    
    private var service: ClickwrapService?
    private weak var listener: ClickwrapListener?
    
    private init() {}
    
    /**
     Initializes the SpotDraft utility with your configuration.
     
     This method must be called once, typically on application startup, before any other
     methods are used. It sets up the network client, repository, and services.
     
     - Parameters:
       - config: The `ClickwrapConfig` object containing your API credentials and settings.
       - listener: An optional object conforming to `ClickwrapListener` to receive asynchronous events.
     - Throws: `ClickwrapError.invalidConfig` if the provided configuration is invalid (e.g., empty `clickwrapId`).
     */
    public func initialize(config: ClickwrapConfig, listener: ClickwrapListener? = nil) throws {
        Logger.shared.isEnabled = config.enableLogging
        Logger.shared.log(level: .info, UtilsConstants.Logging.LogMessages.initializingUtils)
        
        guard !config.clickwrapId.isEmpty else {
            let error = ClickwrapError.invalidConfig(UtilsConstants.ErrorMessages.clickwrapIdEmpty)
            Logger.shared.log(level: .error, error.localizedDescription)
            throw error
        }

        NetworkMonitor.shared.start()
        
        let headers = RequestHeaderFactory.buildHeaders(config: config)
        let httpClient = NetworkClient(baseURL: config.baseURL, defaultHeaders: headers)
        let repository = DefaultClickwrapRepository(
            client: httpClient,
            clickwrapId: config.clickwrapId,
            packageId: config.packageId
        )
        
        self.service = ClickwrapService(repository: repository)
        self.listener = listener
        
        Logger.shared.log(level: .info, UtilsConstants.Logging.LogMessages.utilsInitialized, config.clickwrapId)
    }
    
    /**
     Notifies the utility that a user has viewed an agreement's legal document.
     
     Call this method when a user taps a hyperlink that leads to a legal document. This
     updates the internal state and is crucial for compliance tracking.
     
     - Parameters:
       - agreementId: The unique ID of the agreement that was viewed.
       - url: The URL of the agreement document that was opened.
     */
    public func markAgreementAsViewed(agreementId: Int, url: URL) {
        guard let service = self.service else { return }
        Logger.shared.log(level: .debug, "User viewed agreement:", agreementId)
        
        service.markAgreementAsViewed(agreementId: agreementId, url: url)
        
        Task { await notify { $0.onAgreementViewed(agreementId: agreementId, url: url) } }
    }
    
    /**
     Toggles the acceptance state of a policy.
     
     This method handles the logic for both single and multiple checkbox display types.
     It updates the internal state and notifies the listener of any relevant changes.
     
     - Parameter policyId: The unique ID of the policy to be toggled.
     */
    public func togglePolicyAcceptance(policyId: Int) {
        guard let service = self.service else { return }
        
        if let policies = service.toggleAcceptance(policyId: policyId) {
            Task {
                for policy in policies {
                    await notify { $0.onAcceptanceChange(policyId: policy.id, isAccepted: policy.isAccepted) }
                }
                await notify { $0.onAllAcceptedChange(allAccepted: service.validateAllAccepted()) }
            }
        }
    }
    
    /**
     Loads the clickwrap configuration and policies from the SpotDraft API.
     
     This method fetches all necessary data to render the clickwrap UI. On success,
     it triggers the `onReady(clickwrap:)` method on the registered `ClickwrapListener`.
     
     - Throws: `ClickwrapError` if the utility is not initialized, a network error occurs, or the API response is invalid.
     */
    public func loadClickwrap() async throws {
        guard let service = self.service else { throw ClickwrapError.notInitialized }
        do {
            try await service.loadClickwrap()
            if let data = service.clickwrap {
                // For inline display types, automatically accept all policies.
                if data.displayType == .inline {
                    // All policies are considered for acceptance since 'isRequired' is removed.
                    service.updateAcceptanceStates(for: data.policies.map { p in var mutablePolicy = p; mutablePolicy.isAccepted = true; return mutablePolicy })
                }
                await notify { $0.onReady(clickwrap: service.clickwrap!) }
                await notify { $0.onAllAcceptedChange(allAccepted: service.validateAllAccepted()) }
            }
        } catch {
            await notifyError(error)
            throw error
        }
    }
    
    /**
     Submits the user's acceptance of the policies to the SpotDraft API.
     
     This method validates that all policies have been accepted (where applicable) before sending
     the acceptance data. On success, it triggers the `onSubmitSuccessful(submissionPublicId:)`
     method on the registered `ClickwrapListener`.
     
     - Parameter userIdentifier: A unique identifier for the user (e.g., email or user ID).
     - Throws: `ClickwrapError.policiesNotAccepted` if not all policies are accepted,
               or other `ClickwrapError` types on network/API failure.
     */
    public func submitAcceptance(userIdentifier: String) async throws {
        guard let service = self.service else { throw ClickwrapError.notInitialized }
        
        guard service.validateAllAccepted() else {
            let error = ClickwrapError.policiesNotAccepted
            await notifyError(error)
            throw error
        }
        
        do {
            let submissionId = try await service.submitAcceptance(userIdentifier: userIdentifier)
            await notify { $0.onSubmitSuccessful(submissionPublicId: submissionId) }
        } catch {
            await notifyError(error)
            throw error
        }
    }
    
    /// The currently loaded clickwrap data, or `nil` if not yet loaded or an error occurred.
    public var clickwrap: Clickwrap? {
        get async { service?.clickwrap }
    }
    
    /// A Boolean value indicating if all policies have been accepted by the user.
    public var isAllAccepted: Bool {
        get async { service?.validateAllAccepted() ?? false }
    }
    
    /// Safely notifies the listener on the main thread if a listener is present.
    private func notify(_ block: @escaping @MainActor (ClickwrapListener) -> Void) async {
        if let listener = self.listener {
            await MainActor.run { block(listener) }
        }
    }
    
    /// Safely notifies the listener of an error on the main thread if a listener is present.
    private func notifyError(_ error: Error) async {
        await notify { $0.onError(error) }
    }
}
