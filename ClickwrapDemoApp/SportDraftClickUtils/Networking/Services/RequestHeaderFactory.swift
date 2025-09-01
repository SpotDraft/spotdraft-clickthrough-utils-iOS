import Foundation

/**
 An internal utility responsible for constructing the standard set of HTTP headers required for all API requests.
 
 This factory centralizes header creation logic, ensuring that all outgoing requests are consistently
 and correctly authenticated and identified based on the provided `ClickwrapConfig`. This prevents
 header-related bugs and makes the networking code cleaner.
 */
internal enum RequestHeaderFactory {
    
    /**
     Builds a dictionary of HTTP headers from a `ClickwrapConfig` object.
     
     This function assembles standard headers (`Accept`, `User-Agent`, `clickwrap-id`) and conditionally
     adds domain-related headers (`clickwrap-domain`, `Origin`, `Referer`) if a domain is provided
     in the configuration. It also merges any extra custom headers, allowing for flexible extension
     of request metadata.
     
     - Parameter config: The `ClickwrapConfig` containing the necessary values for header construction.
     - Returns: A `[String: String]` dictionary representing the complete HTTP headers.
     */
    static func buildHeaders(config: ClickwrapConfig) -> [String: String] {
        var headers: [String: String] = [
            UtilsConstants.Headers.acceptKey: UtilsConstants.Headers.acceptValue,
            UtilsConstants.Headers.userAgentKey: UtilsConstants.Headers.userAgentValue,
            UtilsConstants.Headers.clickwrapIdKey: config.clickwrapId
        ]
        
        // Conditionally add domain-related headers, which are crucial for API authentication.
        if let domain = config.domain, !domain.isEmpty {
            headers[UtilsConstants.Headers.clickwrapDomainKey] = domain
            headers[UtilsConstants.Headers.originKey] = domain
            headers[UtilsConstants.Headers.refererKey] = domain
        }

        // Merge any custom headers provided by the developer. This allows for flexibility,
        // such as adding authorization tokens.
        if let extraHeaders = config.extraHeaders {
            // The `uniquingKeysWith` closure ensures that if a key exists in both dictionaries,
            // the value from `extraHeaders` (the new one) is used.
            headers.merge(extraHeaders) { (_, new) in new }
        }
        
        return headers
    }
}
