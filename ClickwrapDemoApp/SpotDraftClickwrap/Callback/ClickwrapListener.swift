import Foundation

/// A listener protocol for receiving asynchronous updates and events from the SpotDraft util's
/// clickwrap utility.
///
/// Implement this protocol and provide an instance to the util to receive real-time feedback
/// on the clickwrap's state. This includes events like successful data loading, changes in
/// policy acceptance, overall acceptance status, submission results, agreement viewing,
/// or encountered errors.
public protocol ClickwrapListener: AnyObject { // Add AnyObject to make it a class-only protocol
    /// Called when the clickwrap data has been successfully loaded from the API.
    /// This is the primary signal that the UI can now be rendered with the fetched
    /// clickwrap configuration.
    /// - Parameter clickwrap: The fully formed `Clickwrap` object containing policies and display information.
    func onReady(clickwrap: Clickwrap)

    /// Called when the acceptance state of a single policy changes.
    /// - Parameters:
    ///   - policyId: The unique ID of the policy that was updated.
    ///   - isAccepted: The new acceptance status of the policy (`true` if accepted, `false` otherwise).
    func onAcceptanceChange(policyId: Int, isAccepted: Bool)

    /// Called whenever the overall acceptance status of all required policies changes.
    /// This is particularly useful for enabling or disabling a primary action button
    /// (e.g., "Submit", "Continue") based on whether all policies are accepted.
    /// - Parameter allAccepted: `true` if all required policies are now accepted; otherwise, `false`.
    func onAllAcceptedChange(allAccepted: Bool)

    /// Called when a user has viewed an agreement's full text. This typically occurs when
    /// the user interacts with a link or button to open the agreement document.
    /// - Parameter agreementId: The unique ID of the agreement that was viewed.
    func onAgreementViewed(agreementId: Int)

    /// Called when the acceptance data has been successfully submitted to the SpotDraft API.
    /// - Parameter submissionPublicId: The public identifier of the created acceptance record, if available from the API.
    ///                                 This can be `nil` if the API does not return a public ID for the submission.
    func onSubmitSuccessful(submissionPublicId: String?)

    /// Called when a non-recoverable error occurs within the clickwrap utility.
    /// Use this callback to display an appropriate error message to the user, log the error,
    /// or take other necessary error handling steps.
    /// - Parameter error: The `ClickwrapError` that occurred, providing details about the error.
    func onError(error: ClickwrapError)

    /// Called when the policy re-acceptance status is determined.
    /// - Parameter result: The `ReAcceptanceResult` object containing the status.
    func onPolicyReAcceptanceStatus(result: ReAcceptanceResult)
}