package AppConfig
import Foundation

enum AppConfigError: Error {
    case invalidURL(String)
    case missingResource(String)
    case invalidTimeout(String)
    case invalidSecurityConfig(String)
}

struct AppConfig: Codable {
    let apiBaseURL: URL
    let licenseEndpoint: URL
    let featureFlags: FeatureFlags
    let timeoutSeconds: TimeInterval?
    let securityConfig: SecurityConfig?

    init(apiBaseURL: URL,
         licenseEndpoint: URL,
         featureFlags: FeatureFlags,
         timeoutSeconds: TimeInterval? = nil,
         securityConfig: SecurityConfig? = nil) {
        self.apiBaseURL = apiBaseURL
        self.licenseEndpoint = licenseEndpoint
        self.featureFlags = featureFlags
        self.timeoutSeconds = timeoutSeconds
        self.securityConfig = securityConfig
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let apiBaseURL = try container.decode(URL.self, forKey: .apiBaseURL)
        let licenseEndpoint = try container.decode(URL.self, forKey: .licenseEndpoint)
        let featureFlags = try container.decodeIfPresent(FeatureFlags.self, forKey: .featureFlags) ?? FeatureFlags.defaultFlags()
        let timeoutSeconds = try container.decodeIfPresent(TimeInterval.self, forKey: .timeoutSeconds)
        let securityConfig = try container.decodeIfPresent(SecurityConfig.self, forKey: .securityConfig)
        self.apiBaseURL = apiBaseURL
        self.licenseEndpoint = licenseEndpoint
        self.featureFlags = featureFlags
        self.timeoutSeconds = timeoutSeconds
        self.securityConfig = securityConfig
        try AppConfig.validateStatic(apiBaseURL: apiBaseURL, licenseEndpoint: licenseEndpoint, timeoutSeconds: timeoutSeconds, securityConfig: securityConfig)
    }

    func validate() throws {
        try AppConfig.validateStatic(apiBaseURL: apiBaseURL, licenseEndpoint: licenseEndpoint, timeoutSeconds: timeoutSeconds, securityConfig: securityConfig)
    }

    static func validateStatic(apiBaseURL: URL, licenseEndpoint: URL, timeoutSeconds: TimeInterval?, securityConfig: SecurityConfig?) throws {
        if apiBaseURL.scheme == nil || apiBaseURL.host?.isEmpty ?? true {
            throw AppConfigError.invalidURL("apiBaseURL")
        }
        if licenseEndpoint.scheme == nil || licenseEndpoint.host?.isEmpty ?? true {
            throw AppConfigError.invalidURL("licenseEndpoint")
        }
        if let t = timeoutSeconds, t < 0 {
            throw AppConfigError.invalidTimeout("timeoutSeconds")
        }
        if let sec = securityConfig {
            if !sec.requireTLS {
                throw AppConfigError.invalidSecurityConfig("requireTLS must be true when securityConfig is provided")
            }
        }
    }

    struct FeatureFlags: Codable {
        let enableNewUI: Bool
        let enableTelemetry: Bool
        let experimentalMode: Bool?

        init(enableNewUI: Bool, enableTelemetry: Bool, experimentalMode: Bool? = nil) {
            self.enableNewUI = enableNewUI
            self.enableTelemetry = enableTelemetry
            self.experimentalMode = experimentalMode
        }

        static func defaultFlags() -> FeatureFlags {
            return FeatureFlags(enableNewUI: false, enableTelemetry: true, experimentalMode: nil)
        }
    }

    struct SecurityConfig: Codable {
        let requireTLS: Bool
        let pinningEnabled: Bool?
        let allowedDomains: [String]?
    }

    enum CodingKeys: String, CodingKey {
        case apiBaseURL = "api_base_url"
        case licenseEndpoint = "license_endpoint"
        case featureFlags = "feature_flags"
        case timeoutSeconds = "timeout_seconds"
        case securityConfig = "security_config"
    }
}

struct AppConfigLoader {
    static func loadFromBundle(fileName: String) throws -> AppConfig {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "json") else {
            throw AppConfigError.missingResource("Resource not found: \(fileName).json")
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let config = try decoder.decode(AppConfig.self, from: data)
        try config.validate()
        return config
    }
}