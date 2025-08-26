import Foundation

/**
 Represents the raw JSON structure returned from the `POST /execute` API endpoint.
 
 This internal model is used exclusively for decoding the server's response after a
 successful consent submission. Its properties are then mapped to a final, public-facing model
 or used to confirm the success of the operation.
 */
internal struct SubmissionResponseModel: Decodable {
    
    /// The unique numeric identifier of the submission record.
    let id: Int?
    
    /// The unique public identifier (UUID) of the submission record.
    let publicId: String?
    
    /// The name of the contract associated with the submission.
    let contractName: String?
    
    /// The internal status of the submission (e.g., "executed").
    let status: String?
    
    /// The user-facing display status.
    let displayStatus: String?
    
    /// The kind or type of the contract.
    let contractKind: String?
    
    /// The creation timestamp of the submission record.
    let created: String?
    
    /// The timestamp when the submission was officially executed.
    let executionDate: String?
}
