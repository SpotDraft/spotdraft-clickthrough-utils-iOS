
import Foundation

/// Defines the rendering style of the clickwrap interaction.
///
/// This enum determines the UI presentation of the policies and acceptance checkboxes,
/// guiding how the user interacts with the clickwrap.
public enum DisplayType: String, Codable {
    /// A single checkbox is shown to accept all policies simultaneously.
    case singleCheckbox = "SINGLE_CHECKBOX"
    /// Each policy has its own individual checkbox for acceptance.
    case multipleCheckbox = "MULTIPLE_CHECKBOX"
    /// Policies are displayed inline, often without explicit checkboxes (acceptance is implied).
    case inline = "INLINE"
    /// The display type is not recognized or supported.
    case unknown = "UNKNOWN"

    public init?(rawValue: String) {
        switch rawValue.uppercased() {
        case UtilsConstants.General.displayTypeSingleCheckbox: self = .singleCheckbox
        case UtilsConstants.General.displayTypeMultipleCheckbox: self = .multipleCheckbox
        case UtilsConstants.General.displayTypeInline: self = .inline
        default: self = .unknown
        }
    }

    /// A utility function to safely convert a raw string value from the API into a `DisplayType` enum.
    ///
    /// - Parameter value: The string value to convert (e.g., "SINGLE_CHECKBOX").
    /// - Returns: The corresponding `DisplayType` enum, or `unknown` if the value is `nil` or does not match any known type.
    public static func fromValue(_ value: String?) -> DisplayType {
        guard let value = value else { return .unknown }
        return DisplayType(rawValue: value) ?? .unknown
    }
}
