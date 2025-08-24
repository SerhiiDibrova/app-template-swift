package com.myapp.settings
import UIKit

extension Notification.Name {
    static let LocalizationDidChange = Notification.Name("LocalizationDidChange")
    static let ThemeDidChange = Notification.Name("ThemeDidChange")
    static let SettingsDidChange = Notification.Name("SettingsDidChange")
}

protocol ThemeUpdatable {
    func applyThemeFromOption(_ option: Int)
}
protocol Localizable {
    func applyLanguage(code: String)
}

class SettingsViewController: UIViewController {
    
    private let themeLabel = UILabel()
    private var themeSegmentedControl: UISegmentedControl!
    
    private let languageLabel = UILabel()
    private let languageButton = UIButton(type: .system)
    
    private let startupLabel = UILabel()
    private let startupSwitch = UISwitch()
    
    private let experimentalLabel = UILabel()
    private let experimentalSwitch = UISwitch()
    
    private let supportedLanguages = [
        (name: "English", code: "en"),
        (name: "Español", code: "es"),
        (name: "Français", code: "fr"),
        (name: "Deutsch", code: "de"),
        (name: "Português", code: "pt")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadSettingsIntoUI()
        localizeUI()
        NotificationCenter.default.addObserver(self, selector: #selector(handleLocalizationDidChange), name: .LocalizationDidChange, object: nil)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .LocalizationDidChange, object: nil)
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = NSLocalizedString("Settings", comment: "")
        
        themeLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        languageLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        startupLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        experimentalLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        themeSegmentedControl = UISegmentedControl(items: ["System","Light","Dark"])
        themeSegmentedControl.selectedSegmentIndex = 0
        themeSegmentedControl.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
        
        languageButton.addTarget(self, action: #selector(pickLanguage), for: .touchUpInside)
        languageButton.contentHorizontalAlignment = .left
        
        startupSwitch.addTarget(self, action: #selector(startupChanged), for: .valueChanged)
        experimentalSwitch.addTarget(self, action: #selector(experimentalChanged), for: .valueChanged)
        
        themeLabel.text = NSLocalizedString("Theme", comment: "")
        languageLabel.text = NSLocalizedString("Language", comment: "")
        startupLabel.text = NSLocalizedString("Launch on Startup", comment: "")
        experimentalLabel.text = NSLocalizedString("Experimental Features", comment: "")
        
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 20
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        
        // Theme row
        let themeRow = UIStackView()
        themeRow.axis = .horizontal
        themeRow.alignment = .center
        themeRow.spacing = 12
        themeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        themeRow.addArrangedSubview(themeLabel)
        themeRow.addArrangedSubview(themeSegmentedControl)
        container.addArrangedSubview(themeRow)
        
        // Language row
        let languageRow = UIStackView()
        languageRow.axis = .horizontal
        languageRow.alignment = .center
        languageRow.spacing = 12
        languageLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        languageRow.addArrangedSubview(languageLabel)
        languageRow.addArrangedSubview(languageButton)
        container.addArrangedSubview(languageRow)
        
        // Startup row
        let startupRow = UIStackView()
        startupRow.axis = .horizontal
        startupRow.alignment = .center
        startupRow.spacing = 12
        startupLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        startupRow.addArrangedSubview(startupLabel)
        startupRow.addArrangedSubview(startupSwitch)
        container.addArrangedSubview(startupRow)
        
        // Experimental row
        let experimentalRow = UIStackView()
        experimentalRow.axis = .horizontal
        experimentalRow.alignment = .center
        experimentalRow.spacing = 12
        experimentalLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        experimentalRow.addArrangedSubview(experimentalLabel)
        experimentalRow.addArrangedSubview(experimentalSwitch)
        container.addArrangedSubview(experimentalRow)
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            container.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16)
        ])
    }
    
    private func loadSettingsIntoUI() {
        let settings = SettingsService.shared.load()
        // Theme
        themeSegmentedControl.selectedSegmentIndex = max(0, min(2, settings.themeOption))
        // Language
        if let index = supportedLanguages.firstIndex(where: { $0.code == settings.languageCode }) {
            languageButton.setTitle(supportedLanguages[index].name, for: .normal)
        } else {
            languageButton.setTitle(languageName(for: settings.languageCode), for: .normal)
        }
        // Startup
        startupSwitch.isOn = settings.startupEnabled
        // Experiments
        experimentalSwitch.isOn = settings.experimentalFeaturesEnabled
    }
    
    @objc private func themeChanged() {
        var settings = SettingsService.shared.load()
        settings.themeOption = themeSegmentedControl.selectedSegmentIndex
        SettingsService.shared.save(settings)
        if let updater = ThemeManager.shared as? ThemeUpdatable {
            updater.applyThemeFromOption(settings.themeOption)
        }
        NotificationCenter.default.post(name: .ThemeDidChange, object: nil)
    }
    
    @objc private func pickLanguage() {
        let alert = UIAlertController(title: NSLocalizedString("Choose Language", comment: ""), message: nil, preferredStyle: .actionSheet)
        for (name, code) in supportedLanguages {
            let action = UIAlertAction(title: name, style: .default) { _ in
                self.setLanguage(code)
            }
            alert.addAction(action)
        }
        let cancel = UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil)
        alert.addAction(cancel)
        if let popover = alert.popoverPresentationController {
            popover.sourceView = languageButton
            popover.sourceRect = languageButton.bounds
        }
        present(alert, animated: true, completion: nil)
    }
    
    private func setLanguage(_ code: String) {
        var settings = SettingsService.shared.load()
        settings.languageCode = code
        SettingsService.shared.save(settings)
        if let localizable = LocalizationManager.shared as? Localizable {
            localizable.applyLanguage(code: code)
        }
        // Always notify about localization change
        NotificationCenter.default.post(name: .LocalizationDidChange, object: nil)
        updateLanguageButtonTitle(for: code)
        localizeUI()
    }
    
    private func updateLanguageButtonTitle(for code: String) {
        if let index = supportedLanguages.firstIndex(where: { $0.code == code }) {
            languageButton.setTitle(supportedLanguages[index].name, for: .normal)
        } else {
            languageButton.setTitle(languageName(for: code), for: .normal)
        }
    }
    
    @objc private func startupChanged() {
        var settings = SettingsService.shared.load()
        settings.startupEnabled = startupSwitch.isOn
        SettingsService.shared.save(settings)
        NotificationCenter.default.post(name: .SettingsDidChange, object: nil)
    }
    
    @objc private func experimentalChanged() {
        var settings = SettingsService.shared.load()
        settings.experimentalFeaturesEnabled = experimentalSwitch.isOn
        SettingsService.shared.save(settings)
        NotificationCenter.default.post(name: .SettingsDidChange, object: nil)
    }
    
    @objc private func localizeUI() {
        self.title = NSLocalizedString("Settings", comment: "")
        themeLabel.text = NSLocalizedString("Theme", comment: "")
        languageLabel.text = NSLocalizedString("Language", comment: "")
        startupLabel.text = NSLocalizedString("Launch on Startup", comment: "")
        experimentalLabel.text = NSLocalizedString("Experimental Features", comment: "")
        // Update button title to current language
        let currentCode = SettingsService.shared.load().languageCode
        updateLanguageButtonTitle(for: currentCode)
    }
    
    @objc private func handleLocalizationDidChange() {
        localizeUI()
    }
    
    private func languageName(for code: String) -> String {
        for (name, c) in supportedLanguages {
            if c == code { return name }
        }
        return code
    }
}