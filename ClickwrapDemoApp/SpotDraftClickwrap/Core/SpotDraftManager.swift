import Foundation
import UIKit

/// A singleton manager for interacting with the SpotDraft clickwrap utility.
///
/// This class provides the primary interface for initializing the util, loading clickwrap
/// configurations, managing policy acceptance, and submitting user agreements.
/// It is designed to be thread-safe and ensures that callbacks are delivered on the main thread.
public class SpotDraftManager {

    private static var applicationContext: UIApplication?

    /// The internal service instance that handles core business logic and data operations.
    private static var actualServiceInstance: ClickwrapService?

    /// The listener instance provided by the client application to receive util events.
    private static weak var actualListenerInstance: ClickwrapListener?

    /// Private initializer to enforce singleton pattern.
    private init() {}

    /// Returns the application context. Throws an exception if the manager has not been initialized.
    internal static func getAppContext() throws -> UIApplication {
        guard let context = applicationContext else {
            throw ClickwrapError.notInitialized
        }
        return context
    }

    /// Initializes the SpotDraftManager with the necessary configuration.
    /// This method must be called successfully before any other util functions are used.
    ///
    /// - Parameters:
    ///   - application: The Android `Application` context. This is crucial to prevent memory leaks.
    ///   - config: The `ClickwrapConfig` containing API credentials and settings.
    /// - Throws: `ClickwrapError.invalidConfig` If the provided `ClickwrapConfig` is invalid (e.g., `clickwrapId` is empty).
    public static func initialize(
        application: UIApplication,
        config: ClickwrapConfig
    ) throws {
        self.applicationContext = application
        // Defensive check: Ensure context is not null after assignment
        if self.applicationContext == nil {
            let error = ClickwrapError.unknownError(message: UtilsConstants.ErrorMessages.managerNullContext)
            Logger.error(error.localizedDescription)
            throw error
        }
        Logger.isEnabled = config.enableLogging
        Logger.info(UtilsConstants.LogCore.managerInitializing)

        if config.clickwrapId.isEmpty {
            let error =
                ClickwrapError.invalidConfig(message: UtilsConstants.LogCore.managerClickwrapIdEmptyError)
            Logger.error(error.localizedDescription)
            throw error
        }

        // Build dependencies for the ClickwrapService
        var headers: [String: String] = [
            UtilsConstants.Headers.acceptKey: UtilsConstants.Headers.acceptValue,
            UtilsConstants.Headers.clientPlatform: UtilsConstants.Headers.ios
        ]
        
        if let packageId = config.packageId {
            headers[UtilsConstants.Headers.packageId] = packageId
        }
        if let domain = config.domain {
            headers[UtilsConstants.Headers.originKey] = domain
        }
        headers[UtilsConstants.Headers.clickwrapIdKey] = config.clickwrapId

        let client = NetworkClient(baseURL: config.baseURL, defaultHeaders: headers)
        let repository = DefaultClickwrapRepository(networkClient: client, clickwrapMapper: ClickwrapMapper(), clickwrapId: config.clickwrapId)

        // Initialize the core service
        actualServiceInstance = ClickwrapService(repository: repository)
        Logger.info(String(format: UtilsConstants.LogCore.managerInitializedWithClickwrapId, config.clickwrapId))
    }

    /// Sets the `ClickwrapListener` to receive callbacks for util events.
    /// This method can be called at any time after `initialize` to set or change the listener.
    ///
    /// - Parameter listener: The `ClickwrapListener` instance to be set. Can be `nil` to clear the listener.
    public static func setClickwrapListener(listener: ClickwrapListener?) {
        actualListenerInstance = listener
        Logger.info(UtilsConstants.LogCore.managerListenerSet)
    }

    /// Initiates the loading of the clickwrap configuration and policies from the SpotDraft API.
    ///
    /// This operation is performed asynchronously. Upon successful loading, the registered
    /// `ClickwrapListener`'s `onReady` method will be called with the fetched `Clickwrap` object,
    /// and `onAllAcceptedChange` will be called to reflect the initial acceptance state.
    /// If an error occurs during the process, `onError` will be called.
    public static func loadClickwrap() {
        Logger.info(UtilsConstants.LogCore.managerLoadingClickwrap)
        guard let currentService = actualServiceInstance else {
            notifyError(ClickwrapError.notInitialized)
            return
        }
        Task {
            do {
                try await currentService.loadClickwrap()
                if let clickwrap = currentService.getClickwrap() {
                    await MainActor.run {
                        actualListenerInstance?.onReady(clickwrap: clickwrap)
                        actualListenerInstance?.onAllAcceptedChange(allAccepted: currentService.validateAllAccepted())
                    }
                    /// always mark all policy accepted when display type inline
                    if clickwrap.displayType == .inline {
                        await MainActor.run {
                            actualListenerInstance?.onAllAcceptedChange(allAccepted: true)
                        }
                    }
                }
            } catch {
                notifyError(error)
            }
        }
    }

    /// Toggles the acceptance state of a specific policy by its ID.
    ///
    /// This method delegates to the internal `ClickwrapService` to update the policy state locally.
    /// Afterwards, it asynchronously notifies the registered `ClickwrapListener` about the
    /// individual policy change (`onAcceptanceChange`) and the overall acceptance status
    /// (`onAllAcceptedChange`).
    ///
    /// - Parameter policyId: The unique integer ID of the policy to toggle its acceptance state.
    public static func togglePolicyAcceptance(policyId: Int) {
        Logger.info(String(format: UtilsConstants.LogCore.managerTogglePolicy, policyId))
        guard let currentService = actualServiceInstance else {
            notifyError(ClickwrapError.notInitialized)
            return
        }

        guard let updatedPolicies = currentService.toggleAcceptance(policyId: policyId) else {
            Logger.debug(UtilsConstants.LogCore.managerToggleNotSupported)
            return
        }

        Task { @MainActor in
            for policy in updatedPolicies {
                actualListenerInstance?.onAcceptanceChange(policyId: policy.id, isAccepted: policy.isAccepted)
            }
            actualListenerInstance?.onAllAcceptedChange(allAccepted: currentService.validateAllAccepted())
        }
    }

    /// Marks a specific agreement as "viewed" in the internal state of the loaded clickwrap.
    ///
    /// This is typically called when a user opens or interacts with a link to view the full text
    /// of an agreement. The registered `ClickwrapListener`'s `onAgreementViewed` method is
    /// then called asynchronously to inform observers.
    ///
    /// - Parameter agreementId: The unique integer ID of the agreement that was viewed.
    public static func markAgreementAsViewed(agreementId: Int) {
        Logger.info(String(format: UtilsConstants.LogCore.managerMarkAgreementViewed, agreementId))
        guard let currentService = actualServiceInstance else {
            notifyError(ClickwrapError.notInitialized)
            return
        }
        currentService.markAgreementAsViewed(agreementId: agreementId)

        Task { @MainActor in
            actualListenerInstance?.onAgreementViewed(agreementId: agreementId)
        }
    }

    /// Submits the user's acceptance of all policies to the SpotDraft API.
    ///
    /// This method first validates that all policies are accepted before proceeding with the
    /// asynchronous submission. On successful submission, the `onSubmitSuccessful` method
    /// on the listener is called. If validation fails or an error occurs during submission,
    /// the `onError` method is called.
    ///
    /// - Parameter userIdentifier: A unique string identifier for the user performing the submission.
    public static func submitAcceptance(
        userIdentifier: String
    ) {
        Logger.info(String(format: UtilsConstants.LogCore.managerSubmittingAcceptance, userIdentifier))
        guard let currentService = actualServiceInstance else {
            notifyError(ClickwrapError.notInitialized)
            return
        }
        Task {
            do {
                if !currentService.validateAllAccepted() {
                    throw ClickwrapError.policiesNotAccepted
                }
                let submissionId = try await currentService.submitAcceptance(userIdentifier: userIdentifier)
                await MainActor.run {
                    actualListenerInstance?.onSubmitSuccessful(submissionPublicId: submissionId)
                }
                currentService.clearClickwrapData()
            } catch {
                notifyError(error)
            }
        }
    }

    /// Initiates the policy re-acceptance workflow for a user.
    ///
    /// This method handles:
    /// 1. Checking the user's current consent status via backend API.
    /// 2. Automatically fetching updated policies if re-acceptance is required.
    ///
    /// - Parameter userIdentifier: Unique identifier for the user.
    public static func checkForPolicyReAcceptance(
        userIdentifier: String
    ) {
        Logger.info(String(format: UtilsConstants.LogCore.managerCheckReacceptance, userIdentifier))
        guard let currentService = actualServiceInstance else {
            Task { @MainActor in
                actualListenerInstance?.onPolicyReAcceptanceStatus(
                    result: .error(error: .notInitialized)
                )
            }
            return
        }

        Task {
            do {
                let response = try await currentService.checkConsentStatus(
                    userIdentifier: userIdentifier
                )
                await MainActor.run { [response] in // Capture response here
                    switch response.consentStatus {
                    case .acceptedLatestVersion:
                        actualListenerInstance?.onPolicyReAcceptanceStatus(result: .notRequired)

                    case .acceptedOlderVersion, .notAccepted:
                        // Re-acceptance required, fetch updated policies
                        Task { [currentService, response] in // Capture currentService and response
                            do {
                                try await currentService.loadClickwrap()
                                if let updatedClickwrap = currentService.getClickwrap() {
                                    await MainActor.run { [response] in // Capture response here
                                        SpotDraftManager.actualListenerInstance?.onPolicyReAcceptanceStatus(
                                            result: .required(
                                                clickwrap: updatedClickwrap,
                                                isRequiredAcceptance: response.triggerAcceptance
                                            )
                                        )
                                        // if display type if inline then trigger onAllAcceptedChange()
                                        if updatedClickwrap.displayType == .inline {
                                            SpotDraftManager.actualListenerInstance?.onAllAcceptedChange(allAccepted: true)
                                        }
                                    }
                                } else {
                                    await MainActor.run {
                                        SpotDraftManager.actualListenerInstance?.onPolicyReAcceptanceStatus(
                                            result: .error(error: ClickwrapError.invalidResponse(message: "Failed to load updated policies for re-acceptance."))
                                        )
                                    }
                                }
                            } catch {
                                SpotDraftManager.notifyError(error)
                                let networkErr = ClickwrapError.networkError(underlyingError: error)
                                await MainActor.run {
                                    actualListenerInstance?.onPolicyReAcceptanceStatus(
                                        result: .error(error: networkErr)
                                    )
                                }
                            }
                        }
                    }
                }
            } catch {
                let anError = ClickwrapError.unknownError(message: error.localizedDescription)
                notifyError(anError)
                Task { @MainActor in
                    actualListenerInstance?.onPolicyReAcceptanceStatus(result: .error(error: anError))
                }
            }
        }
    }

    /// Retrieves the currently loaded `Clickwrap` configuration and data.
    ///
    /// This provides a snapshot of the clickwrap state, including policies and agreements.
    ///
    /// - Returns: The `Clickwrap` object if the util is initialized and data has been loaded,
    ///         otherwise `nil`.
    public static func getClickwrap() -> Clickwrap? {
        Logger.debug(UtilsConstants.LogCore.managerGetClickwrap)
        return actualServiceInstance?.getClickwrap()
    }

    /// Checks if all required policies in the loaded clickwrap are currently accepted.
    ///
    /// This is useful for enabling or disabling UI elements like a "Submit" button.
    ///
    /// - Returns: `true` if all policies are accepted and the util is initialized, `false` otherwise.
    public static func isAllAccepted() -> Bool {
        Logger.debug(UtilsConstants.LogCore.managerCheckAllAccepted)
        return actualServiceInstance?.validateAllAccepted() ?? false
    }

    /// Internal helper function to notify the registered `ClickwrapListener` of an error.
    /// The error notification is always dispatched on the main thread to ensure UI safety.
    ///
    /// - Parameter error: The `Throwable` (exception or error) that occurred.
    private static func notifyError(_ error: Error) {
        Logger.error(
            UtilsConstants.LogCore.managerNotifyingError,
            error.localizedDescription
        )
        Task { @MainActor in
            let clickwrapError: ClickwrapError
            if let knownError = error as? ClickwrapError {
                clickwrapError = knownError
            } else {
                clickwrapError = ClickwrapError.unknownError(message: error.localizedDescription)
            }
            actualListenerInstance?.onError(error: clickwrapError)
        }
    }

    /// Shuts down the SpotDraftManager, releasing resources and cancelling any ongoing coroutines.
    /// This method should be called when the application no longer needs the clickwrap utility
    /// to prevent memory leaks and ensure proper resource management.
    public static func shutdown() {
        Logger.info(UtilsConstants.LogCore.managerShuttingDown)
        actualServiceInstance = nil
        actualListenerInstance = nil
        applicationContext = nil
        Logger.info(UtilsConstants.LogCore.managerShutdownComplete)
    }
}
