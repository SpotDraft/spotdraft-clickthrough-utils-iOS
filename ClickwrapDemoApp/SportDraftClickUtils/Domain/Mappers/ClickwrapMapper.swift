import Foundation
import SwiftUI

/**
 An internal utility responsible for mapping raw API response models to the public-facing `Clickwrap` data model.
 */
internal enum ClickwrapMapper {
    
    /**
     Transforms a `ClickwrapResponseModel` into a `Clickwrap` object.
     
     This function now creates an `AttributedString` for each individual policy from its
     corresponding HTML text and stores it directly on the `Policy` model.
     */
    static func map(_ response: ClickwrapResponseModel) -> Clickwrap {
        // Step 1: Parse hyperlink data from HTML (unchanged).
        var htmlAgreements: [Int: (url: String?, title: String?)] = [:]
        if let htmlTexts = response.settings?.clickwrapTexts {
            for html in htmlTexts {
                let extractedLinks = TextFormatter.extractLinks(from: html)
                for item in extractedLinks {
                    htmlAgreements[item.id] = (item.url, item.title)
                }
            }
        }

        // Step 2: Map to `Agreement` models (unchanged).
        let agreements: [Agreement] = response.agreements?.compactMap { raw in
            let htmlData = htmlAgreements[raw.id]
            return Agreement(
                id: raw.id,
                title: htmlData?.title ?? raw.currentVersion.name ?? UtilsConstants.Defaults.policyTitle,
                publicUrl: htmlData?.url ?? raw.currentVersion.publicUrl,
                isViewed: false
            )
        } ?? []

        // Step 3: Map to `Policy` models, now creating an AttributedString for each.
        let policies: [Policy] = response.agreements?.enumerated().compactMap { index, raw -> Policy? in
            guard let htmlTexts = response.settings?.clickwrapTexts, htmlTexts.indices.contains(index) else {
                return nil
            }
            
            let originalHtml = htmlTexts[index]
            
            // Create the AttributedString for this specific policy.
            let policyAttributedString = TextFormatter.createAttributedStringFromHTML(htmlString: originalHtml) ?? AttributedString(originalHtml)
            
            // Extract a plain-text version for non-UI logic or accessibility.
            let displayTitle = TextFormatter.extractPolicyTitle(from: originalHtml)
            
            return Policy(
                id: raw.id,
                displayTitle: displayTitle.isEmpty ? (raw.currentVersion.name ?? UtilsConstants.Defaults.policyTitle) : displayTitle,
                attributedString: policyAttributedString,
                versionId: raw.currentVersion.id,
                isAccepted: false,
                isRequired: raw.isRequired ?? true
            )
        } ?? []

        // Step 4: Determine the display type (unchanged).
        let displayType: Clickwrap.DisplayType = .init(rawValue: response.settings?.type ?? "") ?? .unknown
        
        // Step 5: Assemble the final Clickwrap object (no longer includes groupDisplayText).
        return Clickwrap(
            policies: policies,
            agreements: agreements,
            publicId: response.publicId,
            displayType: displayType
        )
    }
}
