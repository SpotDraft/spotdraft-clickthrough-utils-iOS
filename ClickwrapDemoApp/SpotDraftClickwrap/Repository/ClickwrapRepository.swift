import Foundation

/// Default implementation of `ClickwrapRepository` that uses `NetworkClient` for API communication.
///
/// This class handles the conversion between util domain models (`Clickwrap`, `Policy`, `Agreement`)
/// and the network-specific request/response models. It also incorporates logging for
/// critical operations and error propagation.
public class DefaultClickwrapRepository {

    private let networkClient: NetworkClient
    private let clickwrapMapper: ClickwrapMapper
    private let clickwrapId: String

    /// Initializes a new `DefaultClickwrapRepository`.
    ///
    /// - Parameters:
    ///   - networkClient: The `NetworkClient` instance used to perform actual HTTP requests.
    ///   - clickwrapMapper: The `ClickwrapMapper` instance for mapping API responses to domain models.
    ///   - clickwrapId: The public ID of the clickwrap this repository is managing.
    internal init(networkClient: NetworkClient, clickwrapMapper: ClickwrapMapper, clickwrapId: String) {
        self.networkClient = networkClient
        self.clickwrapMapper = clickwrapMapper
        self.clickwrapId = clickwrapId
    }

    public func fetchClickwrap() async throws -> Clickwrap {
        Logger.info("\(UtilsConstants.LogCore.tagClickwrapRepo): Fetching clickwrap data for ID: \(clickwrapId)") // Corrected

        do {
            let rawResponse: ClickwrapResponseModel = try await networkClient.send(endpoint: .fetchClickwrap(clickwrapId: clickwrapId), body: nil)

            guard let agreements = rawResponse.agreements, !agreements.isEmpty else {
                let errorMessage = "API response for clickwrap \(clickwrapId) contained no agreements."
                Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): \(errorMessage)") // Corrected
                throw ClickwrapError.invalidResponse(message: UtilsConstants.LogCore.errorMessageNoAgreements)
            }

            let mappedClickwrap = ClickwrapMapper.map(response: rawResponse)
            Logger.info("\(UtilsConstants.LogCore.tagClickwrapRepo): Successfully fetched and mapped \(mappedClickwrap.policies.count) policies for clickwrap ID: \(clickwrapId).") // Corrected
            return mappedClickwrap

        } catch let error as ClickwrapError {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to fetch clickwrap data for ID: \(clickwrapId): \(error.localizedDescription)") // Corrected
            throw error
        } catch {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to fetch clickwrap data for ID: \(clickwrapId): \(error.localizedDescription)") // Corrected
            throw ClickwrapError.unknownError(message: error.localizedDescription)
        }
    }

    public func submitAcceptance(userIdentifier: String, clickwrapPublicId: String?, policies: [Policy], agreements: [Agreement], metadata: ClickwrapSubmitMetadata? = nil) async throws -> String? {
        Logger.info("\(UtilsConstants.LogCore.tagClickwrapRepo): Preparing to submit acceptance for user: \(userIdentifier)...") // Corrected

        let agreementsById = agreements.reduce(into: [Int: Agreement]()) { $0[$1.id] = $1 }

        let agreementPayloads: [AgreementBody] = policies
            .filter { $0.isAccepted }
            .compactMap { policy in
                policy.agreementIds.compactMap { agreementId -> AgreementBody? in
                    guard let agreement = agreementsById[agreementId] else { return nil }
                    return AgreementBody(
                        id: agreementId,
                        versionId: agreement.versionId ?? UtilsConstants.General.defaultVersionIdIfNull,
                        hasClicked: agreement.isViewed
                    )
                }
            }
            .flatMap { $0 } // flatten

        if Logger.isEnabled {
            let debugPayload = agreementPayloads.reduce(into: [String: Bool]()) { $0[String($1.id)] = $1.hasClicked }
            Logger.debug("\(UtilsConstants.LogCore.tagClickwrapRepo): Submission payload details (policyId -> hasClicked): \(String(describing: debugPayload))") // Corrected
        }

        // Map optional ClickwrapSubmitMetadata into AnyCodable dictionaries required by the request model.
        let toAnyCodable: ([String: Any]?) -> [String: AnyCodable]? = { dict in
            dict?.mapValues { AnyCodable($0) }
        }

        let requestBody = SubmissionRequestModel(
            userIdentifier: userIdentifier,
            clickwrapPublicId: clickwrapPublicId,
            agreements: agreementPayloads,
            firstName: metadata?.firstName,
            lastName: metadata?.lastName,
            userEmail: metadata?.userEmail,
            additionalCustomInformation: toAnyCodable(metadata?.additionalCustomInformation),
            keyPointerInformation: toAnyCodable(metadata?.keyPointerInformation),
            externalMetadata: toAnyCodable(metadata?.externalMetadata)
        )

        do {
            let response: SubmissionResponseModel = try await networkClient.send(endpoint: .executeClickwrap(clickwrapId: clickwrapId), body: requestBody)

            let submissionId = response.publicId ?? UtilsConstants.General.submissionIdNA // Corrected to publicId
            Logger.info("\(UtilsConstants.LogCore.tagClickwrapRepo): Acceptance submitted successfully for user \(userIdentifier). Submission ID: \(submissionId)") // Corrected
            return response.publicId // Corrected to publicId

        } catch let error as ClickwrapError {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to submit acceptance for user: \(userIdentifier): \(error.localizedDescription)") // Corrected
            throw error
        } catch {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to submit acceptance for user: \(userIdentifier): \(error.localizedDescription)") // Corrected
            throw ClickwrapError.unknownError(message: error.localizedDescription)
        }
    }

    public func checkConsentStatus(userIdentifier: String) async throws -> ConsentStatusResponse {
        Logger.info("\(UtilsConstants.LogCore.tagClickwrapRepo): Checking consent status for user: \(userIdentifier) (Clickwrap ID: \(self.clickwrapId))") // Corrected

        let requestBody = ConsentStatusRequest(userIdentifier: userIdentifier)

        do {
            let response: ConsentStatusResponse = try await networkClient.send(endpoint: .consentStatusCheck(clickwrapId: clickwrapId), body: requestBody)
            return response
        } catch let error as ClickwrapError {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to check consent status for user \(userIdentifier), clickwrap \(self.clickwrapId): \(error.localizedDescription)") // Corrected
            throw error
        } catch {
            Logger.error("\(UtilsConstants.LogCore.tagClickwrapRepo): Failed to check consent status for user \(userIdentifier), clickwrap \(self.clickwrapId): \(error.localizedDescription)") // Corrected
            throw ClickwrapError.unknownError(message: error.localizedDescription)
        }
    }
}