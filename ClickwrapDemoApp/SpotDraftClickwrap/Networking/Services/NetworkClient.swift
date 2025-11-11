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
    ///
    /// - Parameters:
    ///   - baseURL: The base URL for all API requests (e.g., "https://api.example.com").
    ///   - defaultHeaders: A dictionary of HTTP headers that will be included in every request by default.
    ///   - urlSession: The `URLSession` instance to use for network requests. Defaults to `URLSession.shared`.
    ///   - jsonEncoder: The `JSONEncoder` instance for encoding request bodies. Defaults to a new `JSONEncoder`.
    ///   - jsonDecoder: The `JSONDecoder` instance for decoding response bodies. Defaults to a new `JSONDecoder`.
    public init(baseURL: String, defaultHeaders: [String: String], urlSession: URLSession = .shared, jsonEncoder: JSONEncoder = JSONEncoder(), jsonDecoder: JSONDecoder = JSONDecoder()) {
        self.baseURL = baseURL
        self.defaultHeaders = defaultHeaders
        self.urlSession = urlSession
        self.jsonEncoder = jsonEncoder
        self.jsonDecoder = jsonDecoder
    }
    
    /// Sends an HTTP request to the specified `endpoint` and decodes the JSON response
    /// into an object of type `T`. This is the primary method for all API interactions.
    ///
    /// This is a generic asynchronous function, allowing the type `T` to be determined at compile-time,
    /// which is crucial for `JSONDecoder` without requiring a `Class` reference.
    ///
    /// - Parameters:
    ///   - endpoint: The `APIEndpoint` object defining the target path and HTTP method.
    ///   - body: An optional `Encodable` object representing the request body for POST/PUT requests.
    ///             If provided, the request will include this as a JSON payload.
    /// - Returns: The decoded response object of type `T` if the request is successful (2xx status code).
    /// - Throws:
    ///   - `ClickwrapError.apiError`: If the API returns a non-2xx HTTP status code,
    ///                                 containing the status code and optionally the error body.
    ///   - `ClickwrapError.decodingError`: If the server response cannot be deserialized into type `T`
    ///                                      due to malformed JSON or a mismatch with the data model.
    ///   - `ClickwrapError.networkError`: For other underlying networking issues (e.g., DNS lookup failure, timeout).
    public func send<T: Decodable>(endpoint: APIEndpoint, body: Encodable? = nil) async throws -> T {
        guard var urlComponents = URLComponents(string: baseURL) else {
            throw ClickwrapError.invalidConfig(message: "Invalid base URL")
        }
        urlComponents.path = endpoint.path
        
        guard let url = urlComponents.url else {
            throw ClickwrapError.invalidConfig(message: "Invalid endpoint path")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        
        for (key, value) in defaultHeaders {
            request.addValue(value, forHTTPHeaderField: key)
        }
        
        if let body = body {
            request.addValue(UtilsConstants.Headers.contentTypeJsonValue, forHTTPHeaderField: "Content-Type")
            do {
                request.httpBody = try jsonEncoder.encode(body)
            } catch {
                throw ClickwrapError.decodingError(underlyingError: error)
            }
        }
        
        // ✅ Log full request
        logRequest(request, body: body)
        
        Logger.info(String(format: UtilsConstants.LogCore.infoRequesting, request.httpMethod ?? "UNKNOWN", request.url?.absoluteString ?? "UNKNOWN"))
        
        let (data, response) = try await urlSession.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            let errorMessage = "\(UtilsConstants.ErrorMessages.errorRequestFailed) \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "UNKNOWN") Invalid server response"
            Logger.error(errorMessage)
            throw ClickwrapError.networkError(underlyingError: URLError(.badServerResponse))
        }
        
        // ✅ Log full response
        logResponse(httpResponse, data: data)
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let errorBody = String(data: data, encoding: .utf8) ?? "(empty)"
            let errorMessage = "\(UtilsConstants.ErrorMessages.errorRequestFailed) \(request.httpMethod ?? "UNKNOWN") \(request.url?.absoluteString ?? "UNKNOWN") HTTP \(httpResponse.statusCode) - \(errorBody)"
            Logger.error(errorMessage)
            throw ClickwrapError.apiError(statusCode: httpResponse.statusCode, body: errorBody)
        }
        
        Logger.info(String(format: UtilsConstants.LogCore.infoRequestSuccess, request.httpMethod ?? "UNKNOWN", request.url?.absoluteString ?? "UNKNOWN", httpResponse.statusCode))
        
        do {
            return try jsonDecoder.decode(T.self, from: data)
        } catch {
            throw ClickwrapError.decodingError(underlyingError: error)
        }
    }
}

// MARK: - Logging Helpers

private extension NetworkClient {
    
    /// Logs the details of an outgoing `URLRequest`.
    ///
    /// - Parameters:
    ///   - request: The `URLRequest` that is about to be sent.
    ///   - body: The `Encodable` request body, if any.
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
    
    /// Logs the details of an incoming `HTTPURLResponse`.
    ///
    /// - Parameters:
    ///   - response: The `HTTPURLResponse` received from the server.
    ///   - data: The raw `Data` received in the response body.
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
    
    /// Attempts to pretty-print JSON `Data` into a readable string.
    ///
    /// - Parameter data: The JSON `Data` to pretty-print.
    /// - Returns: A pretty-printed JSON string, or `nil` if the data is not valid JSON.
    func prettyJSON(_ data: Data) -> String? {
        guard let object = try? JSONSerialization.jsonObject(with: data),
              let jsonData = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
              let string = String(data: jsonData, encoding: .utf8) else { return nil }
        return string
    }
    
    /// Masks sensitive information in HTTP headers for logging purposes.
    ///
    /// - Parameter request: The `URLRequest` whose headers are to be masked.
    /// - Returns: A dictionary of headers with sensitive values replaced by "***MASKED***".
    func maskSensitiveHeaders(_ request: URLRequest) -> [String: String] {
        var headers = request.allHTTPHeaderFields ?? [:]
        let sensitiveKeys = ["Authorization", "X-API-Key", "token"]
        for key in sensitiveKeys where headers[key] != nil {
            headers[key] = "***MASKED***"
        }
        return headers
    }
}
