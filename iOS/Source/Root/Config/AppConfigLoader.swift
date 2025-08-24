package AppConfigLoader
import Foundation

public struct AppConfig: Codable {
    public let appName: String
    public let version: String
    public let apiBaseURL: URL
    public let featureFlags: [String: Bool]?

    public init(appName: String, version: String, apiBaseURL: URL, featureFlags: [String: Bool]? = nil) {
        self.appName = appName
        self.version = version
        self.apiBaseURL = apiBaseURL
        self.featureFlags = featureFlags
    }
}

public enum AppConfigLoaderError: Error, LocalizedError {
    case missingConfigFile
    case invalidFormat(Error)
    case invalidSchema(reason: String)

    public var errorDescription: String? {
        switch self {
        case .missingConfigFile:
            return "App configuration file is missing. Please ensure AppConfig.json is included in the app bundle."
        case .invalidFormat(let error):
            return "Failed to decode AppConfig.json: \(error.localizedDescription)"
        case .invalidSchema(let reason):
            return "AppConfig.json validation failed: \(reason)"
        }
    }
}

public protocol AppConfigLoaderProtocol {
    func loadAppConfig() throws -> AppConfig
}

public protocol AppConfigDataProvider {
    func data(forResource resource: String, withExtension ext: String, in bundle: Bundle) throws -> Data
}

public final class AppConfigBundleDataProvider: AppConfigDataProvider {
    public init() {}
    public func data(forResource resource: String, withExtension ext: String, in bundle: Bundle) throws -> Data {
        guard let url = bundle.url(forResource: resource, withExtension: ext) else {
            throw AppConfigLoaderError.missingConfigFile
        }
        return try Data(contentsOf: url)
    }
}

public final class AppConfigLoader: AppConfigLoaderProtocol {
    private let bundle: Bundle
    private let resourceName: String
    private let dataProvider: AppConfigDataProvider?

    public init(bundle: Bundle = .main, resourceName: String = "AppConfig", dataProvider: AppConfigDataProvider? = nil) {
        self.bundle = bundle
        self.resourceName = resourceName
        self.dataProvider = dataProvider
    }

    public func loadAppConfig() throws -> AppConfig {
        let provider = dataProvider ?? AppConfigBundleDataProvider()
        let data: Data
        do {
            data = try provider.data(forResource: resourceName, withExtension: "json", in: bundle)
        } catch {
            throw AppConfigLoaderError.missingConfigFile
        }

        let decoder = JSONDecoder()
        do {
            let config = try decoder.decode(AppConfig.self, from: data)
            try AppConfigLoader.validate(config: config)
            return config
        } catch let decodingError as DecodingError {
            // Attempt to provide actionable schema feedback
            if let raw = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                var issues: [String] = []
                if raw["appName"] == nil { issues.append("Missing key 'appName'") } else if !(raw["appName"] is String) { issues.append("'appName' should be a String") }
                if raw["version"] == nil { issues.append("Missing key 'version'") } else if !(raw["version"] is String) { issues.append("'version' should be a String") }
                if raw["apiBaseURL"] == nil { issues.append("Missing key 'apiBaseURL'") } else if !(raw["apiBaseURL"] is String) { issues.append("'apiBaseURL' should be a String") }
                if !issues.isEmpty {
                    throw AppConfigLoaderError.invalidSchema(reason: issues.joined(separator: "; "))
                } else {
                    throw AppConfigLoaderError.invalidFormat(decodingError)
                }
            } else {
                throw AppConfigLoaderError.invalidFormat(decodingError)
            }
        } catch let validationError as AppConfigLoaderError {
            throw validationError
        } catch {
            throw AppConfigLoaderError.invalidFormat(error)
        }
    }

    private static func validate(config: AppConfig) throws {
        if config.appName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw AppConfigLoaderError.invalidSchema(reason: "appName is empty")
        }
        if config.version.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw AppConfigLoaderError.invalidSchema(reason: "version is empty")
        }
        if config.apiBaseURL.absoluteString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw AppConfigLoaderError.invalidSchema(reason: "apiBaseURL is empty")
        }
        if config.apiBaseURL.scheme == nil || config.apiBaseURL.host == nil {
            throw AppConfigLoaderError.invalidSchema(reason: "apiBaseURL is not a valid URL")
        }
    }
}