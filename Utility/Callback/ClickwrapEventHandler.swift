import Foundation
import SwiftUI

/**
 A protocol for UI components to communicate user interaction events back to a view model or state manager.
 
 This protocol decouples view components (e.g., `SingleCheckboxView`) from the state management logic,
 promoting a clean MVVM pattern. All methods are guaranteed to be called on the main actor.
 */
@MainActor
public protocol ClickwrapEventHandler: AnyObject {
    
    /**
     Notifies the handler that a user has toggled the acceptance state of an individual policy.
     
     - Parameter policyId: The unique identifier of the policy that was changed.
     */
    func didTogglePolicy(policyId: Int)
    
    /**
     Notifies the handler that a user has toggled all required policies at once,
     typically via a single, summarized checkbox.
     */
    func didToggleAllRequiredPolicies()
    
    /**
     Notifies the handler that a user has tapped a hyperlink to view an agreement's legal document.
     
     - Parameters:
        - agreementId: The unique identifier of the agreement that was viewed.
        - url: The URL of the agreement document to be opened.
     */
    func didViewAgreement(agreementId: Int, url: URL)
}
