import UIKit

enum SettingsCategoryID: String, CaseIterable {
    case General
    case Display
    case InventoryData
    case Integrations
}

protocol LanguageManager {
    func refreshUI()
}

protocol ThemeManager {
    func refreshUI()
}

protocol SettingsCategoryProtocol: AnyObject {
    var categoryID: SettingsCategoryID { get }
    var viewController: UIViewController { get }
    var hasUnsavedChanges: Bool { get }
    func saveChanges()
    func cancelChanges()
}

final class GeneralCategoryViewController: UIViewController, SettingsCategoryProtocol {
    let categoryID: SettingsCategoryID = .General
    var viewController: UIViewController { return self }
    private(set) var unsavedChanges: Bool = false
    var hasUnsavedChanges: Bool { return unsavedChanges }

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "General"
        l.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        return l
    }()

    private let enabledSwitch: UISwitch = {
        let s = UISwitch()
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    init() {
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(enabledSwitch)

        enabledSwitch.addTarget(self, action: #selector(didToggleUnsaved(_:)), for: .valueChanged)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            enabledSwitch.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            enabledSwitch.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20)
        ])
    }

    @objc private func didToggleUnsaved(_ sender: UISwitch) {
        unsavedChanges = sender.isOn
    }

    func saveChanges() {
        unsavedChanges = false
        // Persist changes as needed
    }

    func cancelChanges() {
        unsavedChanges = false
        // Revert changes if necessary
    }
}

final class DisplayCategoryViewController: UIViewController, SettingsCategoryProtocol {
    let categoryID: SettingsCategoryID = .Display
    var viewController: UIViewController { return self }
    private(set) var unsavedChanges: Bool = false
    var hasUnsavedChanges: Bool { return unsavedChanges }

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "Display"
        l.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        return l
    }()

    private let themeSwitch: UISwitch = {
        let s = UISwitch()
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    init() {
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(themeSwitch)

        themeSwitch.addTarget(self, action: #selector(didToggleUnsaved(_:)), for: .valueChanged)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            themeSwitch.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            themeSwitch.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20)
        ])
    }

    @objc private func didToggleUnsaved(_ sender: UISwitch) {
        unsavedChanges = sender.isOn
    }

    func saveChanges() {
        unsavedChanges = false
    }

    func cancelChanges() {
        unsavedChanges = false
    }
}

final class InventoryDataCategoryViewController: UIViewController, SettingsCategoryProtocol {
    let categoryID: SettingsCategoryID = .InventoryData
    var viewController: UIViewController { return self }
    private(set) var unsavedChanges: Bool = false
    var hasUnsavedChanges: Bool { return unsavedChanges }

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "Inventory Data"
        l.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        return l
    }()

    private let dataSwitch: UISwitch = {
        let s = UISwitch()
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    init() {
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(dataSwitch)

        dataSwitch.addTarget(self, action: #selector(didToggleUnsaved(_:)), for: .valueChanged)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            dataSwitch.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            dataSwitch.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20)
        ])
    }

    @objc private func didToggleUnsaved(_ sender: UISwitch) {
        unsavedChanges = sender.isOn
    }

    func saveChanges() {
        unsavedChanges = false
    }

    func cancelChanges() {
        unsavedChanges = false
    }
}

final class IntegrationsCategoryViewController: UIViewController, SettingsCategoryProtocol {
    let categoryID: SettingsCategoryID = .Integrations
    var viewController: UIViewController { return self }
    private(set) var unsavedChanges: Bool = false
    var hasUnsavedChanges: Bool { return unsavedChanges }

    private let titleLabel: UILabel = {
        let l = UILabel()
        l.translatesAutoresizingMaskIntoConstraints = false
        l.text = "Integrations"
        l.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        return l
    }()

    private let integrationSwitch: UISwitch = {
        let s = UISwitch()
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    init() {
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        view.addSubview(titleLabel)
        view.addSubview(integrationSwitch)

        integrationSwitch.addTarget(self, action: #selector(didToggleUnsaved(_:)), for: .valueChanged)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            integrationSwitch.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            integrationSwitch.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 20)
        ])
    }

    @objc private func didToggleUnsaved(_ sender: UISwitch) {
        unsavedChanges = sender.isOn
    }

    func saveChanges() {
        unsavedChanges = false
    }

    func cancelChanges() {
        unsavedChanges = false
    }
}

final class SettingsViewController: UIViewController {
    private let contentContainer: UIView = UIView()
    private(set) var currentContentViewController: UIViewController?

    init() {
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        let headerLabel = UILabel()
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.text = "Settings"
        headerLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        view.addSubview(headerLabel)

        contentContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentContainer)

        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            headerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            contentContainer.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 12),
            contentContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    func setContentViewController(_ newVC: UIViewController, animated: Bool) {
        // Avoid re-adding the same controller
        if let current = currentContentViewController, current === newVC {
            return
        }

        // Prepare newVC
        addChild(newVC)
        newVC.view.translatesAutoresizingMaskIntoConstraints = false
        contentContainer.addSubview(newVC.view)
        NSLayoutConstraint.activate([
            newVC.view.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            newVC.view.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            newVC.view.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            newVC.view.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor)
        ])
        newVC.didMove(toParent: self)
        newVC.view.alpha = 0

        let previousVC = currentContentViewController
        currentContentViewController = newVC

        let duration: TimeInterval = animated ? 0.25 : 0.0

        if let oldVC = previousVC {
            oldVC.willMove(toParent: nil)
            UIView.animate(withDuration: duration, animations: {
                oldVC.view.alpha = 0
                newVC.view.alpha = 1
            }, completion: { _ in
                oldVC.removeFromParent()
                oldVC.view.removeFromSuperview()
            })
        } else {
            UIView.animate(withDuration: duration) {
                newVC.view.alpha = 1
            }
        }
    }
}

final class SettingsCoordinator {
    private weak var rootViewController: SettingsViewController?
    private let languageManager: LanguageManager
    private let themeManager: ThemeManager

    private var currentCategory: SettingsCategoryProtocol?
    private var currentCategoryID: SettingsCategoryID?

    private var categoryControllers: [SettingsCategoryID: SettingsCategoryProtocol] = [:]

    init(rootViewController: SettingsViewController,
         languageManager: LanguageManager,
         themeManager: ThemeManager) {
        self.rootViewController = rootViewController
        self.languageManager = languageManager
        self.themeManager = themeManager
    }

    func setInitialCategory(_ id: SettingsCategoryID) {
        switchToCategory(id, animated: false)
    }

    func switchToCategory(_ id: SettingsCategoryID, animated: Bool = true) {
        guard let rootVC = rootViewController else {
            assertionFailure("SettingsCoordinator rootViewController is nil")
            return
        }

        if currentCategoryID == id {
            return
        }

        if let current = currentCategory, current.hasUnsavedChanges {
            presentUnsavedChangesAlert(on: rootVC) { [weak self] action in
                switch action {
                case .save:
                    current.saveChanges()
                    self?.performSwitch(to: id, animated: animated)
                case .discard:
                    current.cancelChanges()
                    self?.performSwitch(to: id, animated: animated)
                case .cancel:
                    break
                }
            }
        } else {
            performSwitch(to: id, animated: animated)
        }
    }

    func cancelCurrentChanges() {
        currentCategory?.cancelChanges()
    }

    func saveCurrentChanges() {
        currentCategory?.saveChanges()
    }

    private func performSwitch(to id: SettingsCategoryID, animated: Bool) {
        guard let rootVC = rootViewController else {
            assertionFailure("SettingsCoordinator rootViewController is nil")
            return
        }

        let target = categoryControllers[id] ?? createCategoryController(for: id)
        categoryControllers[id] = target

        let newVC = target.viewController

        if let current = currentCategory?.viewController {
            // Cross-fade transition managed by SettingsViewController
            rootVC.setContentViewController(newVC, animated: animated)
        } else {
            // First time addition
            rootVC.setContentViewController(newVC, animated: false)
        }

        currentCategory = target
        currentCategoryID = id
        refreshManagersIfNeeded()
    }

    private func createCategoryController(for id: SettingsCategoryID) -> SettingsCategoryProtocol {
        switch id {
        case .General:
            return GeneralCategoryViewController()
        case .Display:
            return DisplayCategoryViewController()
        case .InventoryData:
            return InventoryDataCategoryViewController()
        case .Integrations:
            return IntegrationsCategoryViewController()
        }
    }

    private func refreshManagersIfNeeded() {
        languageManager.refreshUI()
        themeManager.refreshUI()
    }

    private func presentUnsavedChangesAlert(on viewController: UIViewController,
                                            completion: @escaping (UnsavedChangesAction) -> Void) {
        let alert = UIAlertController(title: "Unsaved Changes",
                                      message: "You have unsaved changes. What would you like to do?",
                                      preferredStyle: .alert)

        alert.addAction(UIAlertAction(title: "Save", style: .default, handler: { _ in
            completion(.save)
        }))
        alert.addAction(UIAlertAction(title: "Discard", style: .destructive, handler: { _ in
            completion(.discard)
        }))
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { _ in
            completion(.cancel)
        }))

        viewController.present(alert, animated: true, completion: nil)
    }

    private enum UnsavedChangesAction {
        case save
        case discard
        case cancel
    }
}