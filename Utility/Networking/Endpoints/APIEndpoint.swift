import Foundation

/**
 An enumeration that defines all available API endpoints for the utility.
 
 This approach provides a type-safe way to construct URLs and define HTTP methods,
 preventing errors from manually typing strings. Each case represents a distinct API call,
 encapsulating its relative path and required HTTP method.
 */
internal enum APIEndpoint {
    
    /// Represents the endpoint for fetching the clickwrap configuration.
    /// - Associated Value: `clickwrapId` (String) - The public ID of the clickwrap.
    case fetchClickwrap(clickwrapId: String)
    
    /// Represents the endpoint for submitting the user's acceptance.
    /// - Associated Value: `clickwrapId` (String) - The public ID of the clickwrap being executed.
    case executeClickwrap(clickwrapId: String)

    /// Computes the relative path for the endpoint. This will be appended to the base URL
    /// defined in the `ClickwrapConfig`.
    var path: String {
        let basePath = UtilsConstants.API.publicAPIBasePath
        switch self {
        case .fetchClickwrap(let id):
            return "\(basePath)\(UtilsConstants.API.clickwrapPathComponent)\(id)"
        case .executeClickwrap(let id):
            return "\(basePath)\(UtilsConstants.API.clickwrapPathComponent)\(id)\(UtilsConstants.API.executePathComponent)"
        }
    }

    /// The HTTP method required for the endpoint's request.
    var method: HTTPMethod {
        switch self {
        case .fetchClickwrap:
            return .GET
        case .executeClickwrap:
            return .POST
        }
    }
}

/**
 An enumeration representing standard HTTP methods, used to ensure type safety in network requests.
 */
internal enum HTTPMethod: String {
    case GET
    case POST
    case PUT
    case DELETE
}
