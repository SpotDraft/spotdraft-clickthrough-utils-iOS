import Foundation

/**
 A protocol for receiving asynchronous updates and events from the SpotDraft utility classes.
 
 Conform to this protocol and pass an instance to `SpotDraftManager.initialize()` to receive
 real-time feedback on the utils' state, such as data loading, acceptance changes,
 submission success, or errors. All methods are guaranteed to be called on the main actor.
 */
@MainActor
public protocol ClickwrapListener: AnyObject {
    
    /**
     Called when the clickwrap data has been successfully loaded from the API.
     This is the primary signal that the UI can be rendered with the fetched configuration.
     
     - Parameter clickwrap: The fully formed `Clickwrap` object containing policies and display information.
     */
    func onReady(clickwrap: Clickwrap)
    
    /**
     Called when the acceptance state of a single policy changes.
     
     - Parameters:
       - policyId: The unique ID of the policy that was updated.
       - isAccepted: The new acceptance status of the policy (`true` if accepted, `false` otherwise).
     */
    func onAcceptanceChange(policyId: Int, isAccepted: Bool)
    
    /**
     Called whenever the overall acceptance status of all *required* policies changes.
     This is particularly useful for enabling or disabling a primary action button (e.g., "Submit", "Continue").
     
     - Parameter allAccepted: `true` if all required policies are now accepted; otherwise, `false`.
     */
    func onAllRequiredAcceptedChange(allAccepted: Bool)
    
    /**
     Called when the acceptance data has been successfully submitted to the SpotDraft API.
     
     - Parameter submissionPublicId: The public identifier of the created acceptance record, if available from the API.
     */
    func onSubmitSuccessful(submissionPublicId: String?)
    
    /**
     Called when a non-recoverable error occurs within the utils.
     Use this callback to display an appropriate error message to the user or for logging purposes.
     
     - Parameter error: The `ClickwrapError` that occurred.
     */
    func onError(_ error: Error)
    
    /**
     Called when a user has viewed an agreement's full text via a URL.
     
     - Parameters:
       - agreementId: The unique ID of the agreement that was viewed.
       - url: The URL of the agreement document that was opened.
     */
    func onAgreementViewed(agreementId: Int, url: URL)
}
