import Foundation

public enum ApiClientError: Error {
    case invalidURL
    case httpError(statusCode: Int, data: Data?)
    case network(Error)
    case decoding(Error)
    case unknown
}

public final class ApiClient {

    private let baseURL: URL
    private var defaultHeaders: [String: String]

    public init(baseURL: URL, defaultHeaders: [String: String]? = nil) {
        self.baseURL = baseURL
        self.defaultHeaders = defaultHeaders ?? [:]
    }

    public func setAuthHeader(name: String, value: String) {
        defaultHeaders[name] = value
    }

    public func removeAuthHeader(name: String) {
        defaultHeaders.removeValue(forKey: name)
    }

    public func performRequest<T: Decodable>(_ type: T.Type, endpoint: String, method: String = "GET", body: Data? = nil, completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = URL(string: endpoint, relativeTo: baseURL) else {
            completion(.failure(ApiClientError.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        for (key, value) in defaultHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }
        if let body = body {
            request.httpBody = body
        }

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(.failure(ApiClientError.network(error)))
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    completion(.failure(ApiClientError.unknown))
                    return
                }

                let statusCode = httpResponse.statusCode
                if statusCode < 200 || statusCode >= 300 {
                    completion(.failure(ApiClientError.httpError(statusCode: statusCode, data: data)))
                    return
                }

                guard let data = data else {
                    completion(.failure(ApiClientError.decoding(NSError(domain: "ApiClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data in response"]))))
                    return
                }

                do {
                    let decoded = try JSONDecoder().decode(type, from: data)
                    completion(.success(decoded))
                } catch {
                    completion(.failure(ApiClientError.decoding(error)))
                }
            }
        }

        task.resume()
    }

    public func encodeBody<T: Encodable>(_ value: T) throws -> Data {
        return try JSONEncoder().encode(value)
    }

    public func decodeResponse<T: Decodable>(_ type: T.Type, from data: Data) throws -> T {
        return try JSONDecoder().decode(type, from: data)
    }
}