import Foundation

/// A utility object responsible for mapping data from API response models
/// ([ClickwrapResponseModel]) to the util's internal domain models ([Clickwrap]).
///
/// This mapper handles the transformation, enrichment, and initial structuring
/// of clickwrap data for use within the util's business logic. It ensures that
/// the data consumed by the util's core logic is in a consistent and usable format.
internal class ClickwrapMapper {

    /// Maps a [ClickwrapResponseModel] (received from the API) to the util's public-facing
    /// [Clickwrap] domain model.
    ///
    /// This process involves:
    /// 1. Constructing a list of [Agreement] models from the raw agreement data.
    /// 2. Processing the `clickwrap_texts_raw` from the response to replace placeholders
    ///    with the corresponding agreement titles and create a list of [Policy] models.
    /// 3. Determining the overall [Clickwrap.DisplayType] based on the response settings.
    /// 4. Assembling all mapped components into a complete [Clickwrap] object.
    ///
    /// - Parameter response: The `ClickwrapResponseModel` received from the SpotDraft API. This model
    ///                 contains the raw data from the backend.
    /// - Returns: A fully formed `Clickwrap` domain model, ready for use by the util's business logic.
    static func map(response: ClickwrapResponseModel) -> Clickwrap {
        Logger.debug(UtilsConstants.LogCore.mapperStartMapping) // Corrected

        // Step 1: Map to Agreement models.
        let agreements: [Agreement] = response.agreements?.map { rawAgreement in
            Agreement(
                id: rawAgreement.id,
                title: rawAgreement.currentVersion?.name ?? UtilsConstants.Defaults.policyTitle,
                publicUrl: rawAgreement.currentVersion?.publicUrl,
                versionId: rawAgreement.currentVersion?.id,
                isViewed: false
            )
        } ?? []
        Logger.debug(String(format: UtilsConstants.LogCore.mapperMappedAgreements, agreements.count)) // Corrected

        // Step 2: Process clickwrap_texts_raw, replacing placeholders and creating policies.
        let policies: [Policy] = response.settings?.clickwrapTextsRaw?.map { clickwrapTextRaw in
            var processedText = clickwrapTextRaw.text
            let agreementTitles = formatListWithAnd(items: agreements.map { $0.title }) // Use helper
            var mentionedAgreementIds = Set<Int>()

            if processedText.contains(UtilsConstants.Placeholders.agreementList) {
                processedText = processedText.replacingOccurrences(of: UtilsConstants.Placeholders.agreementList, with: agreementTitles)
                mentionedAgreementIds.formUnion(agreements.map { $0.id })
            }

            // Replace individual agreement placeholders like {#agreement_ID#}
            agreements.forEach { agreement in
                let placeholder = UtilsConstants.Placeholders.agreementIdPrefix + String(agreement.id) + UtilsConstants.Placeholders.agreementIdSuffix
                if processedText.contains(placeholder) {
                    processedText = processedText.replacingOccurrences(of: placeholder, with: agreement.title)
                    mentionedAgreementIds.insert(agreement.id)
                }
            }

            return Policy(
                id: UUID().hashValue,
                content: processedText,
                agreementIds: Array(mentionedAgreementIds),
                versionId: nil,
                isAccepted: false
            )
        } ?? []
        Logger.debug(String(format: UtilsConstants.LogCore.mapperMappedPolicies, policies.count)) // Corrected

        // Step 3: Determine the overall clickwrap display type.
        let displayType = DisplayType(rawValue: response.settings?.type ?? UtilsConstants.General.displayTypeUnknown) ?? .unknown
        Logger.debug(String(format: UtilsConstants.LogCore.mapperDeterminedDisplayType, displayType.rawValue)) // Corrected

        // Step 4: Assemble the final Clickwrap object.
        let clickwrap = Clickwrap(
            policies: policies,
            agreements: agreements,
            publicId: response.publicId,
            displayType: displayType
        )
        Logger.debug(String(format: UtilsConstants.LogCore.mapperFinishedMapping, response.publicId ?? "")) // Corrected
        return clickwrap
    }

    /// Formats a list of strings into a human-readable string with "and" before the last item.
    /// - Parameter items: An array of strings to format.
    /// - Returns: A formatted string (e.g., "Item1, Item2 and Item3").
    static func formatListWithAnd(items: [String]) -> String {
        switch items.count {
        case 0:
            return ""
        case 1:
            return items.first!
        case 2:
            return "\(items.first!) and \(items.last!)"
        default:
            let allButLast = items.dropLast().joined(separator: ", ")
            return "\(allButLast) and \(items.last!)"
        }
    }
}