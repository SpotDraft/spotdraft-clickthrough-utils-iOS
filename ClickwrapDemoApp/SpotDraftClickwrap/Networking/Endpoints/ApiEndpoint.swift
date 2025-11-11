import Foundation

/// Represents standard HTTP methods used in web communication.
///
/// This enum provides a type-safe and readable way to specify the HTTP method
/// for API requests, aligning with common practices found in network libraries.
public enum HTTPMethod: String {
    /// HTTP GET method: Used to request data from a specified resource.
    case get = "GET"
    /// HTTP POST method: Used to send data to a server to create/update a resource.
    case post = "POST"
    /// HTTP PUT method: Used to send data to a server to update a resource.
    case put = "PUT"
}

/// Defines all available API endpoints in a type-safe and structured manner.
///
/// This enum ensures that all API endpoints are centrally managed,
/// providing their specific relative path and required HTTP method. Each endpoint
/// is a case within the enum, allowing for distinct associated values
/// specific to that endpoint. This approach enhances type safety and prevents
/// errors associated with hardcoding URL strings.
public enum APIEndpoint {
    /// Represents the API endpoint for fetching the initial clickwrap configuration.
    ///
    /// Example Path: `/api/v2.1/public/clickwrap/{clickwrapId}`
    ///
    /// - Parameter clickwrapId: The unique public ID (UUID) of the clickwrap to fetch.
    case fetchClickwrap(clickwrapId: String)
    /// Represents the API endpoint for submitting a user's acceptance of the clickwrap policies.
    ///
    /// Example Path: `/api/v2.1/public/clickwrap/{clickwrapId}/execute`
    ///
    /// - Parameter clickwrapId: The unique public ID (UUID) of the clickwrap being executed.
    ///                     This is part of the URL path.
    case executeClickwrap(clickwrapId: String)
    /// Represents the API endpoint for checking the user's consent status for a clickwrap.
    ///
    /// Example Path: `/api/v2.1/public/clickwrap/{clickwrapId}/consent_status`
    ///
    /// - Parameter clickwrapId: The unique public ID (UUID) of the clickwrap to check consent for.
    case consentStatusCheck(clickwrapId: String)

    /// The relative URL path of the API endpoint.
    public var path: String {
        switch self {
        case .fetchClickwrap(let clickwrapId):
            return "/api/v2.1/public/clickwrap/\(clickwrapId)"
        case .executeClickwrap(let clickwrapId):
            return "/api/v2.1/public\(UtilsConstants.API.clickwrapPathComponent)\(clickwrapId)\(UtilsConstants.API.executePathComponent)"
        case .consentStatusCheck(let clickwrapId):
            return "/api/v2.1/public\(UtilsConstants.API.clickwrapPathComponent)\(clickwrapId)\(UtilsConstants.API.consentStatusPathComponent)"
        }
    }

    /// The HTTP method to be used for this API endpoint.
    public var method: HTTPMethod {
        switch self {
        case .fetchClickwrap:
            return .get
        case .executeClickwrap, .consentStatusCheck:
            return .post
        }
    }
}