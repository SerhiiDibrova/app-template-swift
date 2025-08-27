import Foundation

struct Settings: Codable {
    var languageCode: String
    var themeName: String
    var launchOnStartup: Bool
    var autoSave: Bool
    var display: DisplaySettings
    var inventory: InventorySettings
    var inventoryNetwork: InventoryNetworkSettings?

    // Runtime status; not persisted
    var proxyStatus: ProxyStatus?

    // Nested types
    struct DisplaySettings: Codable {
        var gridDensity: Int
        var fontSize: Int
        var itemCardSize: CardSize
    }

    enum CardSize: String, Codable {
        case Small
        case Medium
        case Large
    }

    struct InventorySettings: Codable {
        var dataRefreshInterval: Int
        var bindOnStart: Bool
    }

    struct InventoryNetworkSettings: Codable {
        var useProxy: Bool
        var proxyHost: String
        var proxyPort: Int
    }

    enum ProxyStatus {
        case idle
        case connected
        case disconnected
    }

    static func defaultSettings() -> Settings {
        return Settings(
            languageCode: "en",
            themeName: "System",
            launchOnStartup: false,
            autoSave: true,
            display: DisplaySettings(gridDensity: 2, fontSize: 14, itemCardSize: .Medium),
            inventory: InventorySettings(dataRefreshInterval: 15, bindOnStart: true),
            inventoryNetwork: nil,
            proxyStatus: nil
        )
    }

    func copy() -> Settings {
        return Settings(
            languageCode: self.languageCode,
            themeName: self.themeName,
            launchOnStartup: self.launchOnStartup,
            autoSave: self.autoSave,
            display: self.display,
            inventory: self.inventory,
            inventoryNetwork: self.inventoryNetwork,
            proxyStatus: self.proxyStatus
        )
    }

    // Validation
    enum ValidationError: Error {
        case invalidLanguageCode
        case invalidThemeName
        case invalidGridDensity
        case invalidFontSize
        case invalidDataRefreshInterval
        case invalidProxyHost
        case invalidProxyPort
    }

    func validate() throws {
        let lang = languageCode.trimmingCharacters(in: .whitespacesAndNewlines)
        if lang.isEmpty { throw ValidationError.invalidLanguageCode }
        if lang.count < 2 { throw ValidationError.invalidLanguageCode }

        if themeName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { throw ValidationError.invalidThemeName }

        if display.gridDensity < 1 || display.gridDensity > 4 { throw ValidationError.invalidGridDensity }
        if display.fontSize < 10 || display.fontSize > 24 { throw ValidationError.invalidFontSize }

        if inventory.dataRefreshInterval < 1 || inventory.dataRefreshInterval > 120 { throw ValidationError.invalidDataRefreshInterval }

        if let net = inventoryNetwork, net.useProxy {
            if net.proxyHost.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { throw ValidationError.invalidProxyHost }
            if net.proxyPort < 1 || net.proxyPort > 65535 { throw ValidationError.invalidProxyPort }
        }
    }

    // UI convenience
    var localizedLanguageDisplay: String {
        Locale.current.localizedString(forLanguageCode: languageCode) ?? languageCode
    }

    // Codable conformance excluding proxyStatus from persistence
    enum CodingKeys: String, CodingKey {
        case languageCode
        case themeName
        case launchOnStartup
        case autoSave
        case display
        case inventory
        case inventoryNetwork
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        languageCode = try container.decode(String.self, forKey: .languageCode)
        themeName = try container.decode(String.self, forKey: .themeName)
        launchOnStartup = try container.decode(Bool.self, forKey: .launchOnStartup)
        autoSave = try container.decode(Bool.self, forKey: .autoSave)
        display = try container.decode(DisplaySettings.self, forKey: .display)
        inventory = try container.decode(InventorySettings.self, forKey: .inventory)
        inventoryNetwork = try container.decodeIfPresent(InventoryNetworkSettings.self, forKey: .inventoryNetwork)
        proxyStatus = nil
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(languageCode, forKey: .languageCode)
        try container.encode(themeName, forKey: .themeName)
        try container.encode(launchOnStartup, forKey: .launchOnStartup)
        try container.encode(autoSave, forKey: .autoSave)
        try container.encode(display, forKey: .display)
        try container.encode(inventory, forKey: .inventory)
        try container.encodeIfPresent(inventoryNetwork, forKey: .inventoryNetwork)
        // proxyStatus is not encoded
    }
}