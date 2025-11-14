import Foundation

/// A reusable HTTP client for making API requests using URLSession and Swift Concurrency.
///
/// This client handles request building, execution, response validation, and JSON deserialization,
/// abstracting the complexities of network communication for the util. It's designed to be robust,
/// providing clear error mapping for various network and API failures.
public class NetworkClient {
    
    private let baseURL: String
    private let defaultHeaders: [String: String]
    private let urlSession: URLSession
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder
    
    /// Initializes a new `NetworkClient` instance.
    public init(
        baseURL: String,
        defaultHeaders: [String: String],
        urlSession: URLSession = .shared,
        jsonEncoder: JSONEncoder = JSONEncoder(),
        jsonDecoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.defaultHeaders = defaultHeaders
        self.urlSession = urlSession
        self.jsonEncoder = jsonEncoder
        self.jsonDecoder = jsonDecoder
    }
    
    /// Sends an HTTP request and returns decoded response of type `T`.
    public func send<T: Decodable>(endpoint: APIEndpoint, body: Encodable? = nil) async throws -> T {
        
        // Build URL
        guard var urlComponents = URLComponents(string: baseURL) else {
            throw ClickwrapError.invalidConfig(message: "Invalid base URL")
        }
        urlComponents.path = endpoint.path
        
        guard let url = urlComponents.url else {
            throw ClickwrapError.invalidConfig(message: "Invalid endpoint path")
        }
        
        // Build Request
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        
        // Add headers
        for (key, value) in defaultHeaders {
            request.addValue(value, forHTTPHeaderField: key)
        }
        
        // Add body
        if let body = body {
            request.addValue(UtilsConstants.Headers.contentTypeJsonValue, forHTTPHeaderField: "Content-Type")
            do {
                request.httpBody = try jsonEncoder.encode(body)
            } catch {
                throw ClickwrapError.decodingError(underlyingError: error)
            }
        }
        
        // Log request
        logRequest(request, body: body)
        
        Logger.info(String(format: UtilsConstants.LogCore.infoRequesting, request.httpMethod ?? "UNKNOWN", request.url?.absoluteString ?? "UNKNOWN"))
        
        // Perform request — fully wrapped in do/catch
        let data: Data
        let response: URLResponse
        
        do {
            (data, response) = try await urlSession.data(for: request)
        } catch let urlError as URLError {
            // Map specific URLError codes if desired
            Logger.error("Network request failed: \(urlError.localizedDescription)")
            throw ClickwrapError.networkError(underlyingError: urlError)
        } catch {
            Logger.error("Request failed with unknown error: \(error.localizedDescription)")
            throw ClickwrapError.networkError(underlyingError: error)
        }
        
        // Ensure HTTPURLResponse exists
        guard let httpResponse = response as? HTTPURLResponse else {
            let errorMessage = "\(UtilsConstants.ErrorMessages.errorRequestFailed) \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "UNKNOWN") Invalid server response"
            Logger.error(errorMessage)
            throw ClickwrapError.networkError(underlyingError: URLError(.badServerResponse))
        }
        
        // Log response
        logResponse(httpResponse, data: data)
        
        // Check HTTP Status Codes
        guard (200...299).contains(httpResponse.statusCode) else {
            let errorBody = String(data: data, encoding: .utf8) ?? "(empty)"
            let errorMessage = "\(UtilsConstants.ErrorMessages.errorRequestFailed) \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "UNKNOWN") HTTP \(httpResponse.statusCode) - \(errorBody)"
            Logger.error(errorMessage)
            throw ClickwrapError.apiError(statusCode: httpResponse.statusCode, body: errorBody)
        }
        
        Logger.info(String(format: UtilsConstants.LogCore.infoRequestSuccess,
                           request.httpMethod ?? "UNKNOWN",
                           request.url?.absoluteString ?? "UNKNOWN",
                           httpResponse.statusCode))
        
        // Decode Response
        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw ClickwrapError.decodingError(underlyingError: error)
        }
    }
}


// MARK: - Logging Helpers

private extension NetworkClient {
    
    func logRequest(_ request: URLRequest, body: Encodable?) {
        Logger.debug("➡️ -------- API REQUEST --------")
        Logger.debug("URL: " + (request.url?.absoluteString ?? ""))
        Logger.debug("Method: " + (request.httpMethod ?? ""))
        Logger.debug("Headers: \(maskSensitiveHeaders(request))")
        
        if let body = body,
           let data = try? jsonEncoder.encode(body),
           let pretty = prettyJSON(data) {
            Logger.debug("Body:\n" + pretty)
        } else {
            Logger.debug("Body: (none)")
        }
        
        Logger.debug("➡️ ----------------------------")
    }
    
    func logResponse(_ response: HTTPURLResponse, data: Data) {
        Logger.debug("⬅️ -------- API RESPONSE --------")
        Logger.debug("Status: \(response.statusCode)")
        
        if let pretty = prettyJSON(data) {
            Logger.debug("Response JSON:\n" + pretty)
        }
        else {
            let rawResponseString = String(data: data, encoding: .utf8) ?? "nil"
            Logger.debug("Raw Response:\n" + rawResponseString)
        }
        
        Logger.debug("⬅️ -----------------------------")
    }
    
    func prettyJSON(_ data: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let jsonData = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
              let string = String(data: jsonData, encoding: .utf8) else { return nil }
        return string
    }
    
    func maskSensitiveHeaders(_ request: URLRequest) -> [String: String] {
        var headers = request.allHTTPHeaderFields ?? [:]
        let sensitiveKeys = ["Authorization", "X-API-Key", "token"]
        for key in sensitiveKeys where headers[key] != nil {
            headers[key] = "***MASKED***"
        }
        return headers
    }
}
