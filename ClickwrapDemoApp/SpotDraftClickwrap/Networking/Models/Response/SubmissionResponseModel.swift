import Foundation

/// Represents the raw JSON structure returned from the `POST /execute` API endpoint,
/// which is used for submitting clickwrap acceptance.
///
/// This model captures details about the successful submission, including unique identifiers,
/// status, and timestamps. All fields are nullable as per API contract or for robustness.
public struct SubmissionResponseModel: Codable {
    /// The internal integer ID of the submission record.
    public let id: Int?
    /// The public UUID of the submission record, often used for external reference.
    public let publicId: String?
    /// The name of the contract or clickwrap that was executed.
    public let contractName: String?
    /// The internal status of the submission (e.g., "completed", "pending").
    public let status: String?
    /// A human-readable display status for the submission.
    public let displayStatus: String?
    /// The type or kind of contract that was executed (e.g., "clickwrap").
    public let contractKind: String?
    /// A timestamp string indicating when the submission record was created.
    public let created: String?
    /// A timestamp string indicating when the clickwrap was formally executed/accepted.
    public let executionDate: String?

    enum CodingKeys: String, CodingKey {
        case id
        case publicId = "public_id"
        case contractName = "contract_name"
        case status
        case displayStatus = "display_status"
        case contractKind = "contract_kind"
        case created
        case executionDate = "execution_date"
    }
}