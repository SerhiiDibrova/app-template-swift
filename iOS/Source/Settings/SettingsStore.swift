import Foundation

public enum Theme: String, Codable {
    case light
    case dark
    case system
}

public struct SettingsModel: Codable {
    public var languageCode: String
    public var theme: Theme
    public var notificationsEnabled: Bool
    public var fontSize: Double
    public var regionCode: String?
}

public struct SettingsStore {
    private static let userDefaults = UserDefaults.standard

    public struct Keys {
        public static let languageCode = "Settings.languageCode"
        public static let theme = "Settings.theme"
        public static let notificationsEnabled = "Settings.notificationsEnabled"
        public static let fontSize = "Settings.fontSize"
        public static let regionCode = "Settings.regionCode"
    }

    public static func loadSettings() -> SettingsModel {
        let defaults = defaultSettings()

        let languageCode = userDefaults.string(forKey: Keys.languageCode) ?? defaults.languageCode
        let themeRaw = userDefaults.string(forKey: Keys.theme)
        let theme = Theme(rawValue: themeRaw ?? "") ?? defaults.theme
        let notificationsEnabled = userDefaults.object(forKey: Keys.notificationsEnabled) as? Bool ?? defaults.notificationsEnabled

        let fontSizeStored = userDefaults.object(forKey: Keys.fontSize) as? Double
        let fontSize = (fontSizeStored != nil && fontSizeStored! > 0) ? fontSizeStored! : defaults.fontSize

        let regionCode = userDefaults.string(forKey: Keys.regionCode)

        return SettingsModel(languageCode: languageCode, theme: theme, notificationsEnabled: notificationsEnabled, fontSize: fontSize, regionCode: regionCode)
    }

    public static func saveSettings(_ settings: SettingsModel) {
        userDefaults.set(settings.languageCode, forKey: Keys.languageCode)
        userDefaults.set(settings.theme.rawValue, forKey: Keys.theme)
        userDefaults.set(settings.notificationsEnabled, forKey: Keys.notificationsEnabled)
        userDefaults.set(settings.fontSize, forKey: Keys.fontSize)
        userDefaults.set(settings.regionCode, forKey: Keys.regionCode)
        userDefaults.synchronize()
    }

    public static func resetToDefaults() -> SettingsModel {
        let defaults = defaultSettings()
        saveSettings(defaults)
        return defaults
    }

    private static func defaultSettings() -> SettingsModel {
        return SettingsModel(
            languageCode: Locale.current.languageCode ?? "en",
            theme: .system,
            notificationsEnabled: true,
            fontSize: 14.0,
            regionCode: Locale.current.regionCode
        )
    }
}