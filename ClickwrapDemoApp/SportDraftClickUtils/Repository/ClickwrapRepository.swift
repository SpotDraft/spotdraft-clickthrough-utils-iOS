import Foundation

// MARK: - Protocol Definition

/**
 An internal protocol defining the contract for the data access layer of the clickwrap feature.
 
 This protocol abstracts the details of network communication, allowing the `SpotDraftService`
 to remain independent of the specific implementation (e.g., `NetworkClient`). It defines
 the essential operations: fetching clickwrap data and submitting user acceptance.
 */
internal protocol ClickwrapRepository {
    
    /**
     Fetches the clickwrap configuration from the remote source.
     - Throws: `SpotDraftError` if the network request fails or the response is invalid.
     - Returns: A `Clickwrap` object upon successful retrieval and mapping.
     */
    func fetchClickwrap() async throws -> Clickwrap
    
    /**
     Submits the user's acceptance data to the remote source.
     
     - Parameters:
       - userIdentifier: A unique string identifying the user.
       - clickwrapPublicId: The public ID of the clickwrap configuration being submitted.
       - policies: The array of `Policy` objects containing version and ID information.
       - agreements: The array of `Agreement` objects containing the `isViewed` status.
     - Throws: `SpotDraftError` if the network request or submission fails.
     - Returns: An optional `String` containing the public ID of the successful submission.
     */
    func submitAcceptance(userIdentifier: String, clickwrapPublicId: String?, policies: [Policy], agreements: [Agreement]) async throws -> String?
}


/**
 The default implementation of `ClickwrapRepository` that communicates with the SpotDraft API
 using a generic `NetworkClient`. This class includes detailed logging for each stage of its operations.
 */
internal final class DefaultClickwrapRepository: ClickwrapRepository {
        
    private let client: NetworkClient
    private let clickwrapId: String
    private let packageId: String?
    
    init(client: NetworkClient, clickwrapId: String, packageId: String?) {
        self.client = client
        self.clickwrapId = clickwrapId
        self.packageId = packageId
    }

    
    /// Fetches and maps the clickwrap data from the API, with logging for each step.
    func fetchClickwrap() async throws -> Clickwrap {
        Logger.shared.log(level: .info, "Repository: Fetching clickwrap data for ID: \(clickwrapId)...")
        
        do {
            // --- REQUEST ---
            let rawResponse: ClickwrapResponseModel = try await client.send(.fetchClickwrap(clickwrapId: clickwrapId))
            
            // --- VALIDATION ---
            guard rawResponse.agreements?.isEmpty == false else {
                Logger.shared.log(level: .error, "Repository: Validation failed. API response for clickwrap \(clickwrapId) contained no agreements.")
                throw ClickwrapError.invalidResponse("API response did not contain any agreements.")
            }
            
            // --- MAPPING & SUCCESS ---
            let mappedClickwrap = ClickwrapMapper.map(rawResponse)
            Logger.shared.log(level: .info, "Repository: Successfully fetched and mapped \(mappedClickwrap.policies.count) policies for clickwrap ID: \(clickwrapId).")
            return mappedClickwrap
            
        } catch {
            // --- ERROR ---
            Logger.shared.log(level: .error, "Repository: Failed to fetch clickwrap data for ID \(clickwrapId). Error: \(error.localizedDescription)")
            // Re-throw the original error to be handled by the service layer.
            throw error
        }
    }

    /// Constructs the request body and submits acceptance to the API, with logging for each step.
    func submitAcceptance(userIdentifier: String, clickwrapPublicId: String?, policies: [Policy], agreements: [Agreement]) async throws -> String? {
        Logger.shared.log(level: .info, "Repository: Preparing to submit acceptance for user: \(userIdentifier)...")
        
        struct AgreementBody: Encodable { let id: Int, versionId: Int, hasClicked: Bool }
        struct RequestBody: Encodable { let userIdentifier: String, clickwrapPublicId: String?, agreements: [AgreementBody], packageId: String? }
        
        let agreementViewStatusById = Dictionary(uniqueKeysWithValues: agreements.map { ($0.id, $0.isViewed) })
        let agreementPayloads = policies.map { policy -> AgreementBody in
            let hasClicked = agreementViewStatusById[policy.id] ?? false
            return AgreementBody(id: policy.id, versionId: policy.versionId, hasClicked: hasClicked)
        }
        
        // --- DATA PREPARATION LOG ---
        if Logger.shared.isEnabled {
            let debugPayload = Dictionary(uniqueKeysWithValues: agreementPayloads.map { ("\($0.id)", $0.hasClicked) })
            Logger.shared.log(level: .debug, "Repository: Submission payload details (policyId -> hasClicked): \(debugPayload)")
        }
        
        let requestBody = RequestBody(
            userIdentifier: userIdentifier,
            clickwrapPublicId: clickwrapPublicId,
            agreements: agreementPayloads,
            packageId: self.packageId
        )

        do {
            // --- REQUEST ---
            let response: SubmissionResponseModel = try await client.send(.executeClickwrap(clickwrapId: clickwrapId), body: requestBody)
            
            // --- SUCCESS ---
            let submissionId = response.publicId ?? "N/A"
            Logger.shared.log(level: .info, "Repository: Acceptance submitted successfully for user \(userIdentifier). Submission ID: \(submissionId)")
            return response.publicId
            
        } catch {
            // --- ERROR ---
            Logger.shared.log(level: .error, "Repository: Failed to submit acceptance for user \(userIdentifier). Error: \(error.localizedDescription)")
            // Re-throw the original error.
            throw error
        }
    }
}
