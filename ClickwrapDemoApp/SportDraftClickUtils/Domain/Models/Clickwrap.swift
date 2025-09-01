import Foundation

/**
 The primary public-facing data model for a clickwrap configuration.
 
 It contains the policies to be displayed, the underlying legal agreements, and metadata
 about how the UI should be rendered.
 */
public struct Clickwrap: Equatable {
    
    /// Defines the recommended UI layout for presenting the policies to the user.
    public enum DisplayType: String {
        case singleCheckbox = "SINGLE_CHECKBOX"
        case multipleCheckboxes = "MULTIPLE_CHECKBOX"
        case inline = "INLINE"
        case unknown = "UNKNOWN"
    }
    
    /// The list of interactive `Policy` objects to be displayed in the UI.
    public var policies: [Policy]
    
    /// The list of underlying legal `Agreement` objects associated with the policies.
    public var agreements: [Agreement]
    
    /// The public identifier of the entire clickwrap configuration.
    public let publicId: String?
    
    /// The display style recommended by the backend configuration.
    public var displayType: DisplayType
}
