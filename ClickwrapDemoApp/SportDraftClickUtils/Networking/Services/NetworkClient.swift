import Foundation

/**
 A reusable, modern HTTP client for making API requests with async/await.
 */
internal final class NetworkClient {
    private let baseURL: URL
    private let defaultHeaders: [String: String]
    private let session: URLSession

    init(baseURL: URL, defaultHeaders: [String: String], session: URLSession = .shared) {
        self.baseURL = baseURL
        self.defaultHeaders = defaultHeaders
        self.session = session
    }

    /**
     Sends a request to a specified endpoint and decodes the JSON response.
     - Throws: A `ClickwrapError` for any networking, API, or decoding failures.
     - Returns: An instance of the specified `Decodable` type `T`.
     */
    func send<T: Decodable>(_ endpoint: APIEndpoint, body: Encodable? = nil) async throws -> T {
        guard NetworkMonitor.shared.isReachable else {
            throw ClickwrapError.networkUnavailable
        }
        
        let request = try buildRequest(for: endpoint, body: body)
        Logger.shared.log(level: .info, "\(UtilsConstants.Logging.LogMessages.requesting) \(request.httpMethod ?? "GET") \(request.url!)")
        
        do {
            let (data, response) = try await session.data(for: request)
            try validate(response: response, data: data)
            let decodedObject: T = try JSONCoders.decoder.decode(T.self, from: data)
            Logger.shared.log(level: .info, "\(UtilsConstants.Logging.LogMessages.requestSucceeded) \(T.self)")
            return decodedObject
        } catch let error as ClickwrapError {
            throw error
        } catch let error as DecodingError {
            throw ClickwrapError.decodingError(underlying: error)
        } catch {
            throw ClickwrapError.networkError(underlying: error)
        }
    }

    private func buildRequest(for endpoint: APIEndpoint, body: Encodable?) throws -> URLRequest {
        guard let url = URL(string: endpoint.path, relativeTo: baseURL) else {
            throw ClickwrapError.invalidConfig(UtilsConstants.ErrorMessages.couldNotCreateURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        defaultHeaders.forEach { request.setValue($1, forHTTPHeaderField: $0) }
        
        if let body = body {
            request.httpBody = try? JSONCoders.encoder.encode(body)
            request.setValue(UtilsConstants.Headers.contentTypeValue, forHTTPHeaderField: UtilsConstants.Headers.contentTypeKey)
        }
        return request
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ClickwrapError.invalidResponse(UtilsConstants.ErrorMessages.nonHttpResponse)
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            let body = String(data: data, encoding: .utf8)
            throw ClickwrapError.apiError(statusCode: httpResponse.statusCode, body: body)
        }
    }
}
