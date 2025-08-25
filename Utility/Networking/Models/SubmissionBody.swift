import Foundation

import Foundation

/// Mirrors the raw JSON structure of the `POST /api/v2.1/public/clickwrap/{id}/execute` response.
internal struct SubmissionResponseModel: Decodable {
    let id: Int?
    let publicId: String?
    let contractName: String?
    let status: String?
    let displayStatus: String?
    let contractKind: String?
    let created: String?
    let executionDate: String?
}
