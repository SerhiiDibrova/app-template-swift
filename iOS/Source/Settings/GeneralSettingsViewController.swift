package com.example.app.settings
import UIKit

public protocol GeneralSettingsSource {
    var currentGeneralSettings: GeneralSettings { get }
    func applyGeneralSettings(_ settings: GeneralSettings)
}

public enum LanguageKey: String, CaseIterable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case chinese = "zh"
}

public enum ThemeKey: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case system = "system"
}

public struct GeneralSettings: Equatable {
    var language: LanguageKey
    var theme: ThemeKey
    var launchOnStartup: Bool
    var autoSaveChanges: Bool
}

public final class GeneralSettingsViewController: UIViewController {

    private let languageLabel = UILabel()
    private let languageValueButton = UIButton(type: .system)

    private let themeLabel = UILabel()
    private let themeValueButton = UIButton(type: .system)

    private let launchLabel = UILabel()
    private let launchSwitch = UISwitch()

    private let autoSaveLabel = UILabel()
    private let autoSaveSwitch = UISwitch()

    private let helperLabel = UILabel()

    private let saveButton = UIButton(type: .system)

    private let contentStack = UIStackView()

    var settingsSource: GeneralSettingsSource?

    private var selectedLanguage: LanguageKey = .english
    private var selectedTheme: ThemeKey = .system

    override public func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        configureFromSettings()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        languageLabel.text = NSLocalizedString("settings_general_language_label", comment: "")
        themeLabel.text = NSLocalizedString("settings_general_theme_label", comment: "")
        launchLabel.text = NSLocalizedString("settings_general_launch_on_startup_label", comment: "")
        autoSaveLabel.text = NSLocalizedString("settings_general_auto_save_label", comment: "")
        helperLabel.text = NSLocalizedString("settings_general_helper_text", comment: "")
        helperLabel.textColor = UIColor.secondaryLabel
        helperLabel.numberOfLines = 0
        helperLabel.font = UIFont.systemFont(ofSize: 12)

        [languageLabel, themeLabel, launchLabel, autoSaveLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.setContentHuggingPriority(.required, for: .horizontal)
        }

        languageValueButton.addTarget(self, action: #selector(showLanguagePicker), for: .touchUpInside)
        themeValueButton.addTarget(self, action: #selector(showThemePicker), for: .touchUpInside)

        languageValueButton.contentHorizontalAlignment = .leading
        themeValueButton.contentHorizontalAlignment = .leading

        let languageRow = UIStackView(arrangedSubviews: [languageLabel, languageValueButton])
        languageRow.axis = .horizontal
        languageRow.spacing = 8
        languageRow.alignment = .center
        languageRow.translatesAutoresizingMaskIntoConstraints = false

        let themeRow = UIStackView(arrangedSubviews: [themeLabel, themeValueButton])
        themeRow.axis = .horizontal
        themeRow.spacing = 8
        themeRow.alignment = .center
        themeRow.translatesAutoresizingMaskIntoConstraints = false

        let launchRow = UIStackView(arrangedSubviews: [launchLabel, launchSwitch])
        launchRow.axis = .horizontal
        launchRow.spacing = 8
        launchRow.alignment = .center
        launchRow.translatesAutoresizingMaskIntoConstraints = false

        let autoSaveRow = UIStackView(arrangedSubviews: [autoSaveLabel, autoSaveSwitch])
        autoSaveRow.axis = .horizontal
        autoSaveRow.spacing = 8
        autoSaveRow.alignment = .center
        autoSaveRow.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        contentStack.addArrangedSubview(languageRow)
        contentStack.addArrangedSubview(themeRow)
        contentStack.addArrangedSubview(launchRow)
        contentStack.addArrangedSubview(autoSaveRow)
        contentStack.addArrangedSubview(helperLabel)

        saveButton.setTitle(NSLocalizedString("common_save", comment: ""), for: .normal)
        saveButton.addTarget(self, action: #selector(saveChanges), for: .touchUpInside)

        contentStack.addArrangedSubview(saveButton)

        view.addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func configureFromSettings() {
        let current = settingsSource?.currentGeneralSettings ?? GeneralSettings(language: .english, theme: .system, launchOnStartup: false, autoSaveChanges: true)

        selectedLanguage = current.language
        selectedTheme = current.theme

        languageValueButton.setTitle(languageDisplayName(for: selectedLanguage), for: .normal)
        themeValueButton.setTitle(themeDisplayName(for: selectedTheme), for: .normal)

        launchSwitch.isOn = current.launchOnStartup
        autoSaveSwitch.isOn = current.autoSaveChanges
    }

    @objc private func showLanguagePicker() {
        let alert = UIAlertController(title: NSLocalizedString("settings_general_select_language_title", comment: ""), message: nil, preferredStyle: .actionSheet)

        for lang in LanguageKey.allCases {
            let title = languageDisplayName(for: lang)
            alert.addAction(UIAlertAction(title: title, style: .default, handler: { [weak self] _ in
                self?.setLanguage(lang)
            }))
        }
        alert.addAction(UIAlertAction(title: NSLocalizedString("common_cancel", comment: ""), style: .cancel, handler: nil))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = languageValueButton
            popover.sourceRect = languageValueButton.bounds
        }

        present(alert, animated: true, completion: nil)
    }

    @objc private func showThemePicker() {
        let alert = UIAlertController(title: NSLocalizedString("settings_general_select_theme_title", comment: ""), message: nil, preferredStyle: .actionSheet)

        for theme in ThemeKey.allCases {
            let title = themeDisplayName(for: theme)
            alert.addAction(UIAlertAction(title: title, style: .default, handler: { [weak self] _ in
                self?.setTheme(theme)
            }))
        }
        alert.addAction(UIAlertAction(title: NSLocalizedString("common_cancel", comment: ""), style: .cancel, handler: nil))

        if let popover = alert.popoverPresentationController {
            popover.sourceView = themeValueButton
            popover.sourceRect = themeValueButton.bounds
        }

        present(alert, animated: true, completion: nil)
    }

    private func setLanguage(_ lang: LanguageKey) {
        selectedLanguage = lang
        languageValueButton.setTitle(languageDisplayName(for: lang), for: .normal)
    }

    private func setTheme(_ theme: ThemeKey) {
        selectedTheme = theme
        themeValueButton.setTitle(themeDisplayName(for: theme), for: .normal)
    }

    private func languageDisplayName(for key: LanguageKey) -> String {
        let raw = key.rawValue
        return NSLocalizedString("language_\(raw)", comment: "")
    }

    private func themeDisplayName(for key: ThemeKey) -> String {
        let raw = key.rawValue
        return NSLocalizedString("theme_\(raw)", comment: "")
    }

    public func getUnsavedChanges() -> GeneralSettings? {
        guard let current = settingsSource?.currentGeneralSettings else { return nil }

        let unsaved = GeneralSettings(
            language: selectedLanguage,
            theme: selectedTheme,
            launchOnStartup: launchSwitch.isOn,
            autoSaveChanges: autoSaveSwitch.isOn
        )

        if unsaved == current {
            return nil
        }

        return unsaved
    }

    @objc private func saveChanges() {
        if let changes = getUnsavedChanges() {
            settingsSource?.applyGeneralSettings(changes)
            let alert = UIAlertController(title: NSLocalizedString("settings_general_save_success_title", comment: ""), message: NSLocalizedString("settings_general_save_success_message", comment: ""), preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("common_ok", comment: ""), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        } else {
            let alert = UIAlertController(title: NSLocalizedString("settings_general_no_changes_title", comment: ""), message: NSLocalizedString("settings_general_no_changes_message", comment: ""), preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("common_ok", comment: ""), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    }
}