// package Validation
import Foundation

struct ValidationHelpers {
    static let supportedLanguages: Set<String> = ["en", "es", "fr", "de", "it", "pt", "zh", "ja", "ko"]
    static let supportedThemes: Set<String> = ["System", "Light", "Dark"]

    static let minGridDensity: Int = 1
    static let maxGridDensity: Int = 6

    static let minFontSize: Int = 12
    static let maxFontSize: Int = 26

    static let validCardSizes: Set<String> = ["Small", "Medium", "Large"]

    static let minRefreshIntervalSeconds: TimeInterval = 15
    static let maxRefreshIntervalSeconds: TimeInterval = 3600

    static func validateLanguage(_ code: String) -> (Bool, String?) {
        if supportedLanguages.contains(code) {
            return (true, nil)
        }
        let list = Array(supportedLanguages).sorted().joined(separator: ", ")
        return (false, "Language '\(code)' is not supported. Supported languages: \(list).")
    }

    static func validateTheme(_ theme: String) -> (Bool, String?) {
        if supportedThemes.contains(theme) {
            return (true, nil)
        }
        let list = Array(supportedThemes).sorted().joined(separator: ", ")
        return (false, "Theme '\(theme)' is not supported. Supported themes: \(list).")
    }

    static func validateGridDensity(_ density: Int) -> (Bool, String?) {
        if density >= minGridDensity && density <= maxGridDensity {
            return (true, nil)
        }
        return (false, "Grid density must be between \(minGridDensity) and \(maxGridDensity).")
    }

    static func validateFontSize(_ size: Int) -> (Bool, String?) {
        if size >= minFontSize && size <= maxFontSize {
            return (true, nil)
        }
        return (false, "Font size must be between \(minFontSize) and \(maxFontSize).")
    }

    static func validateItemCardSize(_ size: String) -> (Bool, String?) {
        if validCardSizes.contains(size) {
            return (true, nil)
        }
        let list = Array(validCardSizes).sorted().joined(separator: ", ")
        return (false, "Item card size must be one of: \(list).")
    }

    static func validateRefreshInterval(_ intervalSeconds: TimeInterval) -> (Bool, String?) {
        if intervalSeconds >= minRefreshIntervalSeconds && intervalSeconds <= maxRefreshIntervalSeconds {
            return (true, nil)
        }
        return (false, "Refresh interval must be between \(Int(minRefreshIntervalSeconds)) and \(Int(maxRefreshIntervalSeconds)) seconds.")
    }

    static func validateProxy(useProxy: Bool, host: String?, port: String?) -> (Bool, String?) {
        if !useProxy {
            return (true, nil)
        }
        guard let host = host, !host.isEmpty else {
            return (false, "Proxy host cannot be empty.")
        }
        if !isValidHostname(host) {
            return (false, "Proxy host is invalid.")
        }
        guard let portStr = port, let portInt = Int(portStr) else {
            return (false, "Proxy port must be a number between 1 and 65535.")
        }
        if portInt < 1 || portInt > 65535 {
            return (false, "Proxy port must be between 1 and 65535.")
        }
        return (true, nil)
    }

    private static func isValidHostname(_ host: String) -> Bool {
        if host.isEmpty { return false }
        if host.count > 253 { return false }
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-."))
        return host.rangeOfCharacter(from: allowed.inverted) == nil
    }
}