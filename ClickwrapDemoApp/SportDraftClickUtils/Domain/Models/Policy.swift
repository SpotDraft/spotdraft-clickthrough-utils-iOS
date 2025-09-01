import Foundation
import SwiftUI

/**
 A representation of a single legal policy that a user must interact with.
 */
public struct Policy: Identifiable, Hashable, Equatable {
    /// The unique identifier for the policy.
    public let id: Int
    
    /// The user-facing, plain-text title of the policy.
    public let displayTitle: String
    
    /// The fully rendered `AttributedString` for this policy, containing hyperlinks for UI display.
    public let attributedString: AttributedString
    
    /// The specific version identifier of the policy agreement.
    public let versionId: Int
    
    /// A Boolean value indicating whether the user has accepted this policy.
    public var isAccepted: Bool = false
    
    /// A Boolean value indicating whether this policy is mandatory.
    public var isRequired: Bool = false
}
