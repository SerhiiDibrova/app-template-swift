import UIKit

// MARK: - Models

struct GeneralSettings: Equatable {
    var siteName: String
    var enableAdvanced: Bool

    static func defaultSettings() -> GeneralSettings {
        return GeneralSettings(siteName: "Site", enableAdvanced: false)
    }
}

enum ThemeOption: String, Codable {
    case light
    case dark
    case system
}

struct DisplaySettings: Equatable {
    var theme: ThemeOption
    var fontSize: Float

    static func defaultSettings() -> DisplaySettings {
        return DisplaySettings(theme: .system, fontSize: 14.0)
    }
}

struct InventorySettings: Equatable {
    var autoRestock: Bool
    var restockThreshold: Int

    static func defaultSettings() -> InventorySettings {
        return InventorySettings(autoRestock: true, restockThreshold: 10)
    }
}

struct IntegrationsSettings: Equatable {
    var apiKey: String
    var enabled: Bool

    static func defaultSettings() -> IntegrationsSettings {
        return IntegrationsSettings(apiKey: "", enabled: false)
    }
}

struct SettingsModel: Equatable, Codable {
    var general: GeneralSettings
    var display: DisplaySettings
    var inventory: InventorySettings
    var integrations: IntegrationsSettings

    static func defaultSettings() -> SettingsModel {
        return SettingsModel(
            general: GeneralSettings.defaultSettings(),
            display: DisplaySettings.defaultSettings(),
            inventory: InventorySettings.defaultSettings(),
            integrations: IntegrationsSettings.defaultSettings()
        )
    }
}

// MARK: - Persistence & Localization / Theming (Utility)

final class SettingsStore {
    private static let storageKey = "com.example.SettingsModel"

    static func save(_ model: SettingsModel) {
        if let data = try? JSONEncoder().encode(model) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    static func load() -> SettingsModel {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let model = try? JSONDecoder().decode(SettingsModel.self, from: data) {
            return model
        }
        return SettingsModel.defaultSettings()
    }
}

extension Notification.Name {
    static let LanguageChanged = Notification.Name("LanguageChanged")
    static let ThemeChanged = Notification.Name("ThemeChanged")
}

final class LanguageManager {
    static let shared = LanguageManager()
    private(set) var currentLanguage: String = "en"

    private let translations: [String: [String: String]] = [
        "en": [
            "Settings": "Settings",
            "General": "General",
            "Display": "Display",
            "Inventory/Data": "Inventory/Data",
            "Integrations": "Integrations",
            "Save": "Save",
            "Cancel": "Cancel",
            "Reset Defaults": "Reset Defaults",
            "Categories": "Categories",
            "Site Name": "Site Name",
            "Enable Advanced": "Enable Advanced",
            "Font Size": "Font Size",
            "Theme": "Theme",
            "Light": "Light",
            "Dark": "Dark",
            "System": "System",
            "Auto Restock": "Auto Restock",
            "Restock Threshold": "Restock Threshold",
            "API Key": "API Key",
            "Enabled": "Enabled",
            "Site Name is required": "Site Name is required",
            "Reset to Defaults?": "Reset to Defaults?",
            "Reset all in-memory values to defaults?": "Reset all in-memory values to their defaults?",
            "Discard changes?": "Discard changes?",
            "You have unsaved changes. Do you want to revert to the last saved settings?": "You have unsaved changes. Do you want to revert to the last saved settings?"
        ],
        "es": [
            "Settings": "Configuración",
            "General": "General",
            "Display": "Visualización",
            "Inventory/Data": "Inventario/Datos",
            "Integrations": "Integraciones",
            "Save": "Guardar",
            "Cancel": "Cancelar",
            "Reset Defaults": "Restablecer valores",
            "Categories": "Categorías",
            "Site Name": "Nombre del sitio",
            "Enable Advanced": "Habilitar Avanzado",
            "Font Size": "Tamaño de fuente",
            "Theme": "Tema",
            "Light": "Claro",
            "Dark": "Oscuro",
            "System": "Sistema",
            "Auto Restock": "Reabastecimiento automático",
            "Restock Threshold": "Umbral de reabastecimiento",
            "API Key": "Clave API",
            "Enabled": "Habilitado",
            "Site Name is required": "Se requiere nombre del sitio",
            "Reset to Defaults?": "Restablecer a valores predeterminados?",
            "Reset all in-memory values to defaults?": "¿Restablezar todos los valores en memoria a sus predeterminados?",
            "Discard changes?": "Descartar cambios?",
            "You have unsaved changes. Do you want to revert to the last saved settings?": "Tienes cambios sin guardar. ¿Quieres volver a la configuración guardada por última vez?"
        ]
    ]

    func localized(_ key: String) -> String {
        translations[currentLanguage]?[key] ?? key
    }

    func setLanguage(_ code: String) {
        currentLanguage = code
        NotificationCenter.default.post(name: .LanguageChanged, object: nil)
    }
}

// Simple Theme Manager
enum AppTheme {
    case light, dark
}

final class ThemeManager {
    static let shared = ThemeManager()
    private(set) var currentTheme: AppTheme = .light

    func applyTheme(to view: UIView) {
        switch currentTheme {
        case .light:
            view.tintColor = UIColor.systemBlue
        case .dark:
            view.tintColor = UIColor.systemOrange
        }
        for sub in view.subviews {
            applyTheme(to: sub)
        }
    }

    func setTheme(_ theme: AppTheme) {
        currentTheme = theme
        NotificationCenter.default.post(name: .ThemeChanged, object: nil)
    }
}

// MARK: - Protocol for Category Views

enum Category: CaseIterable {
    case general
    case display
    case inventory
    case integrations

    var titleKey: String {
        switch self {
        case .general: return "General"
        case .display: return "Display"
        case .inventory: return "Inventory/Data"
        case .integrations: return "Integrations"
        }
    }

    var iconName: String {
        switch self {
        case .general: return "gearshape"
        case .display: return "paintbrush"
        case .inventory: return "shippingbox"
        case .integrations: return "link"
        }
    }
}

protocol SettingsCategoryProtocol: AnyObject {
    var category: Category { get }
    var unsavedChanges: Bool { get }
    func loadFromModel(_ model: SettingsModel)
    func commitToModel(_ model: inout SettingsModel)
    func resetToDefault()
    func localizeAll()
    func applyTheme()
    func validate() -> Bool
    func validationMessage() -> String?
}

// MARK: - Per-Category View Controllers

final class GeneralSettingsViewController: UIViewController, SettingsCategoryProtocol {
    let category: Category = .general

    private var current: GeneralSettings = GeneralSettings.defaultSettings()
    private var lastSaved: GeneralSettings = GeneralSettings.defaultSettings()
    private var isUIUpdating = false
    private var validationMessageInternal: String?

    // UI
    private let siteNameLabel = UILabel()
    private let siteNameField = UITextField()
    private let validationLabel = UILabel()
    private let advancedLabel = UILabel()
    private let advancedSwitch = UISwitch()

    var unsavedChanges: Bool {
        return current != lastSaved
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        localizeAll()
        applyTheme()
        updateUI()
        updateValidationUI()
    }

    private func setupUI() {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        siteNameLabel.translatesAutoresizingMaskIntoConstraints = false
        siteNameLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)

        siteNameField.translatesAutoresizingMaskIntoConstraints = false
        siteNameField.borderStyle = .roundedRect
        siteNameField.accessibilityIdentifier = "General_siteName"

        validationLabel.translatesAutoresizingMaskIntoConstraints = false
        validationLabel.textColor = .systemRed
        validationLabel.font = UIFont.systemFont(ofSize: 12)

        advancedLabel.translatesAutoresizingMaskIntoConstraints = false
        advancedSwitch.translatesAutoresizingMaskIntoConstraints = false
        advancedSwitch.accessibilityIdentifier = "General_advanced"
        advancedLabel.translatesAutoresizingMaskIntoConstraints = false

        let hStack = UIStackView(arrangedSubviews: [advancedLabel, advancedSwitch])
        hStack.axis = .horizontal
        hStack.spacing = 12
        hStack.alignment = .center
        hStack.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [
            siteNameLabel,
            siteNameField,
            validationLabel,
            hStack
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])

        siteNameField.addTarget(self, action: #selector(textChanged), for: .editingChanged)
        advancedSwitch.addTarget(self, action: #selector(switchChanged), for: .valueChanged)
    }

    @objc private func textChanged() {
        guard !isUIUpdating else { return }
        current.siteName = siteNameField.text ?? ""
        updateValidationUI()
    }

    @objc private func switchChanged() {
        guard !isUIUpdating else { return }
        current.enableAdvanced = advancedSwitch.isOn
        updateValidationUI()
    }

    private func updateUI() {
        isUIUpdating = true
        siteNameField.text = current.siteName
        advancedSwitch.isOn = current.enableAdvanced
        isUIUpdating = false
        updateValidationUI()
    }

    private func updateValidationUI() {
        if validate() {
            validationLabel.text = ""
            validationMessageInternal = nil
        } else {
            validationLabel.text = validationMessage()
        }
    }

    func loadFromModel(_ model: SettingsModel) {
        self.current = model.general
        self.lastSaved = model.general
        updateUI()
    }

    func commitToModel(_ model: inout SettingsModel) {
        model.general = current
        lastSaved = current
    }

    func resetToDefault() {
        current = GeneralSettings.defaultSettings()
        updateUI()
        updateValidationUI()
    }

    func localizeAll() {
        siteNameLabel.text = LanguageManager.shared.localized("Site Name")
        advancedLabel.text = LanguageManager.shared.localized("Enable Advanced")
        validationLabel.text = ""
        validationLabel.accessibilityIdentifier = "General_validation"
    }

    func applyTheme() {
        view.backgroundColor = UIColor.systemBackground
    }

    func validate() -> Bool {
        return !current.siteName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func validationMessage() -> String? {
        if validate() { return nil }
        return LanguageManager.shared.localized("Site Name is required")
    }
}

// Display Settings VC
final class DisplaySettingsViewController: UIViewController, SettingsCategoryProtocol {
    let category: Category = .display

    private var current: DisplaySettings = DisplaySettings.defaultSettings()
    private var lastSaved: DisplaySettings = DisplaySettings.defaultSettings()
    private var isUIUpdating = false

    private let themeLabel = UILabel()
    private let themeSegment = UISegmentedControl()
    private let fontSizeLabel = UILabel()
    private let fontSizeSlider = UISlider()
    private let validationLabel = UILabel()

    var unsavedChanges: Bool { return current != lastSaved }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        localizeAll()
        applyTheme()
        updateUI()
    }

    private func setupUI() {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        themeLabel.translatesAutoresizingMaskIntoConstraints = false
        themeLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)

        themeSegment.translatesAutoresizingMaskIntoConstraints = false
        themeSegment.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
        themeSegment.accessibilityIdentifier = "Display_theme"

        fontSizeLabel.translatesAutoresizingMaskIntoConstraints = false
        fontSizeLabel.text = LanguageManager.shared.localized("Font Size")
        fontSizeLabel.font = UIFont.systemFont(ofSize: 14)

        fontSizeSlider.translatesAutoresizingMaskIntoConstraints = false
        fontSizeSlider.minimumValue = 10
        fontSizeSlider.maximumValue = 24
        fontSizeSlider.addTarget(self, action: #selector(fontSizeChanged), for: .valueChanged)

        validationLabel.translatesAutoresizingMaskIntoConstraints = false
        validationLabel.textColor = .systemRed
        validationLabel.font = UIFont.systemFont(ofSize: 12)

        let stack = UIStackView(arrangedSubviews: [
            themeLabel,
            themeSegment,
            fontSizeLabel,
            fontSizeSlider,
            validationLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    @objc private func themeChanged() {
        switch themeSegment.selectedSegmentIndex {
        case 0: current.theme = .light
        case 1: current.theme = .dark
        default: current.theme = .system
        }
        updateValidationUI()
    }

    @objc private func fontSizeChanged() {
        current.fontSize = fontSizeSlider.value
        updateValidationUI()
    }

    private func updateUI() {
        isUIUpdating = true
        fontSizeSlider.value = current.fontSize
        switch current.theme {
        case .light: themeSegment.selectedSegmentIndex = 0
        case .dark: themeSegment.selectedSegmentIndex = 1
        case .system: themeSegment.selectedSegmentIndex = 2
        }
        isUIUpdating = false
        updateValidationUI()
    }

    private var isUIUpdating: Bool = false

    private func updateValidationUI() {
        // Font size validation example
        let valid = current.fontSize >= 10 && current.fontSize <= 24
        if valid {
            validationLabel.text = ""
        } else {
            validationLabel.text = LanguageManager.shared.localized("Font Size") + " out of range"
        }
    }

    func loadFromModel(_ model: SettingsModel) {
        self.current = model.display
        self.lastSaved = model.display
        updateUI()
    }

    func commitToModel(_ model: inout SettingsModel) {
        model.display = current
        lastSaved = current
    }

    func resetToDefault() {
        current = DisplaySettings.defaultSettings()
        updateUI()
        updateValidationUI()
    }

    func localizeAll() {
        themeLabel.text = LanguageManager.shared.localized("Theme")
        // Segments titles
        themeSegment.setTitle(LanguageManager.shared.localized("Light"), forSegmentAt: 0)
        themeSegment.setTitle(LanguageManager.shared.localized("Dark"), forSegmentAt: 1)
        themeSegment.setTitle(LanguageManager.shared.localized("System"), forSegmentAt: 2)
        fontSizeLabel.text = LanguageManager.shared.localized("Font Size")
        validationLabel.accessibilityIdentifier = "Display_validation"
    }

    func applyTheme() {
        view.backgroundColor = UIColor.systemBackground
    }

    func validate() -> Bool {
        // Always valid in this simple example; could validate font size
        return current.fontSize >= 10 && current.fontSize <= 24
    }

    func validationMessage() -> String? {
        if validate() { return nil }
        return LanguageManager.shared.localized("Font Size") + " out of range"
    }
}

// Inventory Settings VC
final class InventorySettingsViewController: UIViewController, SettingsCategoryProtocol {
    let category: Category = .inventory

    private var current: InventorySettings = InventorySettings.defaultSettings()
    private var lastSaved: InventorySettings = InventorySettings.defaultSettings()
    private var isUIUpdating = false

    private let autoRestockLabel = UILabel()
    private let autoRestockSwitch = UISwitch()
    private let restockLabel = UILabel()
    private let thresholdSlider = UISlider()
    private let thresholdValueLabel = UILabel()
    private let validationLabel = UILabel()

    var unsavedChanges: Bool { return current != lastSaved }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        localizeAll()
        applyTheme()
        updateUI()
        updateValidationUI()
    }

    private func setupUI() {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        autoRestockLabel.translatesAutoresizingMaskIntoConstraints = false
        autoRestockLabel.text = LanguageManager.shared.localized("Auto Restock")

        autoRestockSwitch.translatesAutoresizingMaskIntoConstraints = false
        autoRestockSwitch.addTarget(self, action: #selector(autoRestockChanged), for: .valueChanged)
        autoRestockSwitch.accessibilityIdentifier = "Inventory_autoRestock"

        restockLabel.translatesAutoresizingMaskIntoConstraints = false
        restockLabel.text = LanguageManager.shared.localized("Restock Threshold")

        thresholdSlider.translatesAutoresizingMaskIntoConstraints = false
        thresholdSlider.minimumValue = 0
        thresholdSlider.maximumValue = 100
        thresholdSlider.addTarget(self, action: #selector(thresholdChanged), for: .valueChanged)

        thresholdValueLabel.translatesAutoresizingMaskIntoConstraints = false
        thresholdValueLabel.textAlignment = .right

        validationLabel.translatesAutoresizingMaskIntoConstraints = false
        validationLabel.textColor = .systemRed
        validationLabel.font = UIFont.systemFont(ofSize: 12)

        let stack = UIStackView(arrangedSubviews: [
            autoRestockLabel,
            autoRestockSwitch,
            restockLabel,
            thresholdSlider,
            thresholdValueLabel,
            validationLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    @objc private func autoRestockChanged() {
        current.autoRestock = autoRestockSwitch.isOn
        updateValidationUI()
    }

    @objc private func thresholdChanged() {
        current.restockThreshold = Int(thresholdSlider.value)
        thresholdValueLabel.text = "Current: \(current.restockThreshold)"
        updateValidationUI()
    }

    private func updateUI() {
        isUIUpdating = true
        autoRestockSwitch.isOn = current.autoRestock
        thresholdSlider.value = Float(current.restockThreshold)
        thresholdValueLabel.text = "Current: \(current.restockThreshold)"
        isUIUpdating = false
        updateValidationUI()
    }

    private func updateValidationUI() {
        // Simple validation: threshold should be non-negative
        let valid = current.restockThreshold >= 0
        if valid {
            validationLabel.text = ""
        } else {
            validationLabel.text = "Threshold must be >= 0"
        }
    }

    func loadFromModel(_ model: SettingsModel) {
        self.current = model.inventory
        self.lastSaved = model.inventory
        updateUI()
    }

    func commitToModel(_ model: inout SettingsModel) {
        model.inventory = current
        lastSaved = current
    }

    func resetToDefault() {
        current = InventorySettings.defaultSettings()
        updateUI()
        updateValidationUI()
    }

    func localizeAll() {
        autoRestockLabel.text = LanguageManager.shared.localized("Auto Restock")
        restockLabel.text = LanguageManager.shared.localized("Restock Threshold")
        validationLabel.accessibilityIdentifier = "Inventory_validation"
    }

    func applyTheme() {
        view.backgroundColor = UIColor.systemBackground
    }

    func validate() -> Bool {
        return current.restockThreshold >= 0
    }

    func validationMessage() -> String? {
        if validate() { return nil }
        return "Invalid threshold"
    }
}

// Integrations Settings VC
final class IntegrationsSettingsViewController: UIViewController, SettingsCategoryProtocol {
    let category: Category = .integrations

    private var current: IntegrationsSettings = IntegrationsSettings.defaultSettings()
    private var lastSaved: IntegrationsSettings = IntegrationsSettings.defaultSettings()

    private let apiKeyLabel = UILabel()
    private let apiKeyField = UITextField()
    private let enabledLabel = UILabel()
    private let enabledSwitch = UISwitch()
    private let validationLabel = UILabel()

    var unsavedChanges: Bool { return current != lastSaved }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        localizeAll()
        applyTheme()
        updateUI()
        updateValidationUI()
    }

    private func setupUI() {
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemBackground

        apiKeyLabel.translatesAutoresizingMaskIntoConstraints = false
        apiKeyLabel.text = LanguageManager.shared.localized("API Key")

        apiKeyField.translatesAutoresizingMaskIntoConstraints = false
        apiKeyField.borderStyle = .roundedRect
        apiKeyField.accessibilityIdentifier = "Integrations_apiKey"

        enabledLabel.translatesAutoresizingMaskIntoConstraints = false
        enabledLabel.text = LanguageManager.shared.localized("Enabled")

        enabledSwitch.translatesAutoresizingMaskIntoConstraints = false
        enabledSwitch.addTarget(self, action: #selector(enabledChanged), for: .valueChanged)

        validationLabel.translatesAutoresizingMaskIntoConstraints = false
        validationLabel.textColor = .systemRed
        validationLabel.font = UIFont.systemFont(ofSize: 12)

        let stack = UIStackView(arrangedSubviews: [
            apiKeyLabel,
            apiKeyField,
            enabledLabel,
            enabledSwitch,
            validationLabel
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    @objc private func enabledChanged() {
        current.enabled = enabledSwitch.isOn
        updateValidationUI()
    }

    private func updateUI() {
        apiKeyField.text = current.apiKey
        enabledSwitch.isOn = current.enabled
        updateValidationUI()
    }

    private func updateValidationUI() {
        // If enabled, API key must be non-empty
        let valid = !current.enabled || !(current.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if valid {
            validationLabel.text = ""
        } else {
            validationLabel.text = "API Key is required when enabled"
        }
    }

    func loadFromModel(_ model: SettingsModel) {
        self.current = model.integrations
        self.lastSaved = model.integrations
        updateUI()
    }

    func commitToModel(_ model: inout SettingsModel) {
        model.integrations = current
        lastSaved = current
    }

    func resetToDefault() {
        current = IntegrationsSettings.defaultSettings()
        updateUI()
        updateValidationUI()
    }

    func localizeAll() {
        apiKeyLabel.text = LanguageManager.shared.localized("API Key")
        enabledLabel.text = LanguageManager.shared.localized("Enabled")
        validationLabel.accessibilityIdentifier = "Integrations_validation"
    }

    func applyTheme() {
        view.backgroundColor = UIColor.systemBackground
    }

    func validate() -> Bool {
        return !current.enabled || !current.apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func validationMessage() -> String? {
        if validate() { return nil }
        return "API Key is required when enabled"
    }
}

// MARK: - Settings View Controller (Container)

final class SettingsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    // UI Components
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let categoriesButton = UIButton(type: .system)

    private let leftTableView = UITableView()
    private let contentContainerView = UIView()
    private let bottomBar = UIView()
    private let btnSave = UIButton(type: .system)
    private let btnCancel = UIButton(type: .system)
    private let btnResetDefaults = UIButton(type: .system)
    private let statusLabel = UILabel()
    private var leftWidthConstraint: NSLayoutConstraint!

    // Data
    private let categories: [Category] = Category.allCases
    private var categoryVCs: [Category: SettingsCategoryProtocol] = [:]
    private var currentCategory: Category = .general
    private var currentChildVC: UIViewController?

    private var lastSavedModel: SettingsModel = SettingsModel.defaultSettings()

    // Layout helpers
    private var isRegularLayout: Bool {
        return traitCollection.horizontalSizeClass == .regular
    }

    // Initialization
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupCategoryControllers()
        loadInitialModel()
        localizeAll()
        applyTheme()
        NotificationCenter.default.addObserver(self, selector: #selector(languageChanged), name: .LanguageChanged, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(themeChanged), name: .ThemeChanged, object: nil)
        updateSelectedCategoryUI(animated: false)
        updateLayoutForCurrentSizeClass(animated: false)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateLayoutForCurrentSizeClass(animated: true)
    }

    private func setupUI() {
        // Header
        headerView.translatesAutoresizingMaskIntoConstraints = false
        headerView.backgroundColor = UIColor.systemBlue
        view.addSubview(headerView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.boldSystemFont(ofSize: 18)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        headerView.addSubview(titleLabel)

        categoriesButton.translatesAutoresizingMaskIntoConstraints = false
        categoriesButton.setTitle(LanguageManager.shared.localized("Categories"), for: .normal)
        categoriesButton.addTarget(self, action: #selector(showCategoriesPopover), for: .touchUpInside)
        headerView.addSubview(categoriesButton)

        // Left pane
        leftTableView.translatesAutoresizingMaskIntoConstraints = false
        leftTableView.delegate = self
        leftTableView.dataSource = self
        leftTableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")
        leftTableView.rowHeight = 54
        leftTableView.tableFooterView = UIView()
        leftTableView.accessibilityIdentifier = "SettingsCategoryTable"
        view.addSubview(leftTableView)

        // Right content
        contentContainerView.translatesAutoresizingMaskIntoConstraints = false
        contentContainerView.backgroundColor = .clear
        view.addSubview(contentContainerView)

        // Bottom bar
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.backgroundColor = UIColor.systemGray6
        view.addSubview(bottomBar)

        btnSave.translatesAutoresizingMaskIntoConstraints = false
        btnSave.setTitle(LanguageManager.shared.localized("Save"), for: .normal)
        btnSave.addTarget(self, action: #selector(onSave), for: .touchUpInside)
        btnSave.accessibilityIdentifier = "btnSave"
        bottomBar.addSubview(btnSave)

        btnCancel.translatesAutoresizingMaskIntoConstraints = false
        btnCancel.setTitle(LanguageManager.shared.localized("Cancel"), for: .normal)
        btnCancel.addTarget(self, action: #selector(onCancel), for: .touchUpInside)
        btnCancel.accessibilityIdentifier = "btnCancel"
        bottomBar.addSubview(btnCancel)

        btnResetDefaults.translatesAutoresizingMaskIntoConstraints = false
        btnResetDefaults.setTitle(LanguageManager.shared.localized("Reset Defaults"), for: .normal)
        btnResetDefaults.addTarget(self, action: #selector(onResetDefaults), for: .touchUpInside)
        btnResetDefaults.accessibilityIdentifier = "btnResetDefaults"
        bottomBar.addSubview(btnResetDefaults)

        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.textColor = .systemRed
        statusLabel.numberOfLines = 0
        bottomBar.addSubview(statusLabel)

        leftWidthConstraint = leftTableView.widthAnchor.constraint(equalToConstant: 210)

        setupInitialConstraints()
    }

    private func setupInitialConstraints() {
        // Header
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 64),

            // Left pane and content
            leftTableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            leftTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            leftTableView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),
            leftWidthConstraint,

            contentContainerView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            contentContainerView.leadingAnchor.constraint(equalTo: leftTableView.trailingAnchor),
            contentContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentContainerView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),

            // Bottom bar
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomBar.heightAnchor.constraint(equalToConstant: 60),

            btnSave.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor, constant: 16),
            btnSave.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),

            btnCancel.centerXAnchor.constraint(equalTo: bottomBar.centerXAnchor, constant: -80),
            btnCancel.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),

            btnResetDefaults.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -16),
            btnResetDefaults.centerYAnchor.constraint(equalTo: bottomBar.centerYAnchor),

            statusLabel.topAnchor.constraint(equalTo: bottomBar.topAnchor, constant: 8),
            statusLabel.leadingAnchor.constraint(equalTo: bottomBar.leadingAnchor, constant: 16),
            statusLabel.trailingAnchor.constraint(equalTo: bottomBar.trailingAnchor, constant: -16)
        ])
        // Additional constraints for header internals
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])
        NSLayoutConstraint.activate([
            categoriesButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -12),
            categoriesButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor)
        ])
    }

    // Layout updates for adaptive behavior
    private func updateLayoutForCurrentSizeClass(animated: Bool) {
        let isRegular = isRegularLayout
        leftWidthConstraint.constant = isRegular ? 210 : 0
        leftTableView.isHidden = !isRegular
        categoriesButton.isHidden = isRegular
        if animated {
            UIView.animate(withDuration: 0.25) {
                self.view.layoutIfNeeded()
            }
        } else {
            self.view.layoutIfNeeded()
        }
        // Ensure the current category view is visible
        currentChildVC?.view.setNeedsLayout()
    }

    private func loadInitialModel() {
        lastSavedModel = SettingsStore.load()
        // Load per-category controllers with model
        for (cat, vc) in categoryVCs {
            vc.loadFromModel(lastSavedModel)
            _ = cat
        }
        // Show first category by default
        switchToCategory(.general, preserveSelection: true)
    }

    private func setupCategoryControllers() {
        // Instantiate category VCs and map
        let generalVC = GeneralSettingsViewController()
        let displayVC = DisplaySettingsViewController()
        let inventoryVC = InventorySettingsViewController()
        let integrationsVC = IntegrationsSettingsViewController()

        categoryVCs[.general] = generalVC
        categoryVCs[.display] = displayVC
        categoryVCs[.inventory] = inventoryVC
        categoryVCs[.integrations] = integrationsVC
    }

    private func switchToCategory(_ category: Category, preserveSelection: Bool) {
        // Do not reload if same
        if currentCategory == category { return }
        // Remove current child
        if let current = currentChildVC {
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
        }

        guard let vcProtocol = categoryVCs[category], let vc = vcProtocol as? UIViewController else { return }

        // Add as child
        addChild(vc)
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        contentContainerView.addSubview(vc.view)
        NSLayoutConstraint.activate([
            vc.view.topAnchor.constraint(equalTo: contentContainerView.topAnchor),
            vc.view.leadingAnchor.constraint(equalTo: contentContainerView.leadingAnchor),
            vc.view.trailingAnchor.constraint(equalTo: contentContainerView.trailingAnchor),
            vc.view.bottomAnchor.constraint(equalTo: contentContainerView.bottomAnchor)
        ])
        vc.didMove(toParent: self)

        // Do not reload from lastSavedModel on switch; rely on per-category in-memory state
        currentChildVC = vc
        currentCategory = category
        updateSelectedCategoryUI(animated: true)
        // Accessibility
        UIAccessibility.post(notification: .layoutChanged, argument: vc.view)
    }

    private func updateSelectedCategoryUI(animated: Bool) {
        leftTableView.reloadData()
        if animated {
            UIView.transition(with: contentContainerView, duration: 0.25, options: .transitionCrossDissolve, animations: {})
        }
    }

    // MARK: - Actions

    @objc private func onSave() {
        // Validate all categories
        var invalidMessages: [String] = []
        for vc in categoryVCs.values {
            if !vc.validate(), let msg = vc.validationMessage() {
                invalidMessages.append(msg)
            }
        }
        if !invalidMessages.isEmpty {
            // Show inline validation summary
            statusLabel.text = invalidMessages.first
            statusLabel.textColor = .systemRed
            return
        }

        // Commit all category changes to a fresh model
        var newModel = lastSavedModel
        for (cat, vc) in categoryVCs {
            vc.commitToModel(&newModel)
            _ = cat
        }
        SettingsStore.save(newModel)
        lastSavedModel = newModel
        // Sync lastSaved for each VC (refresh in-memory state to reflect saved)
        for (cat, vc) in categoryVCs {
            vc.loadFromModel(lastSavedModel)
            _ = cat
        }
        statusLabel.text = LanguageManager.shared.localized("Settings") + " saved."
        statusLabel.textColor = .systemGreen
    }

    @objc private func onCancel() {
        // If there are unsaved changes, confirm
        let hasChanges = categoryVCs.values.contains { $0.unsavedChanges }
        if hasChanges {
            let alert = UIAlertController(title: LanguageManager.shared.localized("Discard changes?"), message: LanguageManager.shared.localized("You have unsaved changes. Do you want to revert to the last saved settings?"), preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
            alert.addAction(UIAlertAction(title: "Revert", style: .destructive, handler: { [weak self] _ in
                self?.revertToLastSaved()
            }))
            present(alert, animated: true, completion: nil)
        } else {
            statusLabel.text = ""
        }
    }

    private func revertToLastSaved() {
        for (cat, vc) in categoryVCs {
            vc.loadFromModel(lastSavedModel)
            _ = cat
        }
        statusLabel.text = LanguageManager.shared.localized("Settings") + " reverted."
        statusLabel.textColor = .systemBlue
    }

    @objc private func onResetDefaults() {
        let alert = UIAlertController(title: LanguageManager.shared.localized("Reset to Defaults?"), message: LanguageManager.shared.localized("Reset all in-memory values to defaults?"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Reset Defaults"), style: .destructive, handler: { [weak self] _ in
            self?.resetAllToDefaults()
        }))
        present(alert, animated: true, completion: nil)
    }

    private func resetAllToDefaults() {
        for (cat, vc) in categoryVCs {
            vc.resetToDefault()
            // Reflect default in memory (don't persist)
            _ = cat
        }
        statusLabel.text = "Defaults loaded in memory."
        statusLabel.textColor = .systemBlue
    }

    // MARK: - Localization & Theming

    @objc private func languageChanged() {
        localizeAll()
    }

    @objc private func themeChanged() {
        applyTheme()
    }

    func localizeAll() {
        titleLabel.text = LanguageManager.shared.localized("Settings")
        categoriesButton.setTitle(LanguageManager.shared.localized("Categories"), for: .normal)
        btnSave.setTitle(LanguageManager.shared.localized("Save"), for: .normal)
        btnCancel.setTitle(LanguageManager.shared.localized("Cancel"), for: .normal)
        btnResetDefaults.setTitle(LanguageManager.shared.localized("Reset Defaults"), for: .normal)

        // Update per-category UI
        for (_, vc) in categoryVCs {
            vc.localizeAll()
        }

        // Reload category list to reflect localized titles
        leftTableView.reloadData()
    }

    func applyTheme() {
        ThemeManager.shared.applyTheme(to: view)
        headerView.backgroundColor = UIColor.systemBlue
        statusLabel.textColor = .systemRed
    }

    // MARK: - Categories Popover (Compact width)

    @objc private func showCategoriesPopover() {
        let alert = UIAlertController(title: LanguageManager.shared.localized("Categories"), message: nil, preferredStyle: .actionSheet)
        for cat in categories {
            let title = LanguageManager.shared.localized(cat.titleKey)
            alert.addAction(UIAlertAction(title: title, style: .default, handler: { [weak self] _ in
                self?.switchToCategory(cat, preserveSelection: true)
            }))
        }
        alert.addAction(UIAlertAction(title: LanguageManager.shared.localized("Cancel"), style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    // MARK: - Table View Data Source (Category List)

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return categories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cat = categories[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)

        var title = LanguageManager.shared.localized(cat.titleKey)
        if title == cat.titleKey {
            // Fallback
            title = LanguageManager.shared.localized(cat.titleKey)
        }
        cell.textLabel?.text = title
        cell.imageView?.image = UIImage(systemName: cat.iconName)

        // Selected highlight
        if cat == currentCategory {
            cell.backgroundColor = UIColor.systemBlue
            cell.textLabel?.textColor = .white
        } else {
            cell.backgroundColor = .clear
            cell.textLabel?.textColor = UIColor.label
        }

        cell.accessibilityIdentifier = "CategoryCell_\(indexPath.row)"
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cat = categories[indexPath.row]
        switchToCategory(cat, preserveSelection: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    // MARK: - Helpers

    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Helpers to create a sample environment (end)

// Note: The above implementation provides core functionality per the solution design.
// The UI is implemented in code with adaptive layout behavior for iPad (regular width) and iPhone (compact width).
// Per-category views preserve in-memory state, support loading from a SettingsModel, and commit changes back to the model.
// Localization and theming hooks are wired to LanguageManager and ThemeManager, and a simple SettingsStore persists data.