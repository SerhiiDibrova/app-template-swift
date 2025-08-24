package Licensing
import Foundation

public protocol AppConfigProviding {
    var licensingRemoteEndpoint: URL? { get }
    var licensingRemoteTimeout: TimeInterval { get }
    var licensingRemoteEnabled: Bool { get }
}

public struct AppConfig: AppConfigProviding {
    public let licensingRemoteEndpoint: URL?
    public let licensingRemoteTimeout: TimeInterval
    public let licensingRemoteEnabled: Bool

    public init(endpoint: URL?, timeout: TimeInterval, enabled: Bool) {
        self.licensingRemoteEndpoint = endpoint
        self.licensingRemoteTimeout = timeout
        self.licensingRemoteEnabled = enabled
    }
}

public protocol BootstrapCoordinating {
    func updateProgress(step: String)
}

public protocol LocalLicensingValidator {
    func validateLocally() -> Bool
    func licenseKey() -> String?
}

public protocol RemoteValidationClient {
    func validateRemotely(with licenseKey: String, timeout: TimeInterval, endpoint: URL?, completion: @escaping (RemoteValidationResult) -> Void)
}

public enum RemoteValidationResult {
    case success
    case invalidLicense(reason: String)
    case networkError(reason: String)
    case timeout(reason: String)
}

public enum LicensingError: Error {
    case invalidLicense(reason: String)
    case remoteUnavailable(reason: String)
    case retryLater
    case exitRequired
}

public final class LicensingManager {

    private let appConfig: AppConfigProviding
    private let coordinator: BootstrapCoordinating
    private let localValidator: LocalLicensingValidator
    private let remoteValidator: RemoteValidationClient

    public init(appConfig: AppConfigProviding,
                coordinator: BootstrapCoordinating,
                localValidator: LocalLicensingValidator,
                remoteValidator: RemoteValidationClient) {
        self.appConfig = appConfig
        self.coordinator = coordinator
        self.localValidator = localValidator
        self.remoteValidator = remoteValidator
    }

    public func validate(completion: @escaping (Result<Void, LicensingError>) -> Void) {
        coordinator.updateProgress(step: "Licensing: starting local validation")
        if localValidator.validateLocally() {
            coordinator.updateProgress(step: "Licensing: local validation passed")
            DispatchQueue.main.async {
                completion(.success(()))
            }
            return
        }

        coordinator.updateProgress(step: "Licensing: local validation failed, attempting remote validation if enabled")

        if appConfig.licensingRemoteEnabled {
            guard let licenseKey = localValidator.licenseKey() else {
                DispatchQueue.main.async {
                    completion(.failure(.exitRequired))
                }
                return
            }

            coordinator.updateProgress(step: "Licensing: remote validation in progress")
            remoteValidator.validateRemotely(with: licenseKey, timeout: appConfig.licensingRemoteTimeout, endpoint: appConfig.licensingRemoteEndpoint) { result in
                DispatchQueue.main.async {
                    switch result {
                    case .success:
                        completion(.success(()))
                    case .invalidLicense(let reason):
                        completion(.failure(.invalidLicense(reason: reason)))
                    case .networkError(let reason):
                        completion(.failure(.remoteUnavailable(reason: reason)))
                    case .timeout(let reason):
                        completion(.failure(.retryLater))
                    }
                }
            }
        } else {
            DispatchQueue.main.async {
                completion(.failure(.exitRequired))
            }
        }
    }
}

public final class InMemoryLocalLicensingValidator: LocalLicensingValidator {
    private let key: String?
    private let isValid: Bool

    public init(licenseKey: String?, isValid: Bool) {
        self.key = licenseKey
        self.isValid = isValid
    }

    public func validateLocally() -> Bool {
        return isValid
    }

    public func licenseKey() -> String? {
        return key
    }
}

public final class URLSessionRemoteValidationClient: RemoteValidationClient {
    private let endpointURL: URL?

    public init(endpointURL: URL?) {
        self.endpointURL = endpointURL
    }

    public func validateRemotely(with licenseKey: String, timeout: TimeInterval, endpoint: URL?, completion: @escaping (RemoteValidationResult) -> Void) {
        let urlToUse = endpoint ?? endpointURL
        guard let url = urlToUse else {
            completion(.networkError(reason: "Endpoint not configured"))
            return
        }

        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        request.httpMethod = "POST"
        let payload = ["license": licenseKey]
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
        } catch {
            completion(.networkError(reason: "Invalid request"))
            return
        }
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let err = error as NSError? {
                if err.domain == NSURLErrorDomain && (err.code == NSURLErrorTimedOut) {
                    completion(.timeout(reason: "Request timed out"))
                } else {
                    completion(.networkError(reason: "Network error: \(err.localizedDescription)"))
                }
                return
            }

            if let http = response as? HTTPURLResponse {
                switch http.statusCode {
                case 200:
                    completion(.success)
                case 401, 403:
                    completion(.invalidLicense(reason: "Invalid license"))
                case 404:
                    completion(.invalidLicense(reason: "License key not found"))
                default:
                    if http.statusCode >= 500 {
                        completion(.networkError(reason: "Server error: \(http.statusCode)"))
                    } else {
                        completion(.networkError(reason: "Unexpected response: \(http.statusCode)"))
                    }
                }
            } else {
                completion(.networkError(reason: "No valid response"))
            }
        }
        task.resume()
    }
}