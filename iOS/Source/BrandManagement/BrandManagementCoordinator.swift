package BrandManagement

import UIKit

public protocol BrandManagementFillEntityMapper {}

public final class DefaultBrandManagementFillEntityMapper: BrandManagementFillEntityMapper {}

public protocol BrandManagementConfigurable {
    func configure(repository: BrandRepositoryProtocol)
    func configure(mapper: BrandManagementFillEntityMapper?)
}

public protocol BrandManagementBridge: AnyObject {
    var onBrandSelected: ((Any) -> Void)? { get set }
}

public protocol BrandManagementLocalizationConfigurable {
    func configure(localization: LocalizationServiceProtocol)
}

public protocol BrandManagementDetailConfigurable {
    func setSelectedItem(_ item: Any)
}

public protocol LocalizationServiceProtocol {
    func localizedString(forKey key: String) -> String
}

public final class SharedServices {
    static let shared = SharedServices()
    private init() {}
    private var localizationService: LocalizationServiceProtocol?
    func resolveLocalization() -> LocalizationServiceProtocol {
        if let svc = localizationService { return svc }
        let svc = DefaultLocalizationService()
        localizationService = svc
        return svc
    }
}

public final class DefaultLocalizationService: LocalizationServiceProtocol {
    public init() {}
    public func localizedString(forKey key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
}

public class BrandManagementCoordinator {
    private let repository: BrandRepositoryProtocol
    private weak var hostViewController: UIViewController?

    public init(repository: BrandRepositoryProtocol) {
        self.repository = repository
    }

    public func startBrandManagementModule(from host: UIViewController) {
        self.hostViewController = host

        let storyboard = UIStoryboard(name: "BrandManagement", bundle: nil)
        guard let brandMgmtVC = storyboard.instantiateViewController(withIdentifier: "BrandManagementViewController") as? UIViewController else {
            return
        }

        let mapper = DefaultBrandManagementFillEntityMapper()

        // Localization resolution
        let localization = SharedServices.shared.resolveLocalization()

        // Enforce conformance for repository/configurator
        guard let configurable = brandMgmtVC as? BrandManagementConfigurable else {
            assertionFailure("BrandManagementViewController must conform to BrandManagementConfigurable")
            return
        }
        configurable.configure(repository: repository)
        configurable.configure(mapper: mapper)

        // Enforce bridge conformance
        guard let bridge = brandMgmtVC as? BrandManagementBridge else {
            assertionFailure("BrandManagementViewController must conform to BrandManagementBridge")
            return
        }
        bridge.onBrandSelected = { [weak self] item in
            self?.handleBrandSelected(item)
        }

        // Localization for view controller if supported
        if let localizationConfigurable = brandMgmtVC as? BrandManagementLocalizationConfigurable {
            localizationConfigurable.configure(localization: localization)
        }

        if let nav = host.navigationController {
            nav.pushViewController(brandMgmtVC, animated: true)
        } else {
            host.present(brandMgmtVC, animated: true, completion: nil)
        }
    }

    private func handleBrandSelected(_ item: Any) {
        let storyboard = UIStoryboard(name: "BrandManagement", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(withIdentifier: "BrandDetailViewController") as? UIViewController else {
            return
        }

        // Configure detail if possible
        if let detailConfigurable = detailVC as? BrandManagementConfigurable {
            detailConfigurable.configure(repository: repository)
            detailConfigurable.configure(mapper: DefaultBrandManagementFillEntityMapper())
        } else {
            assertionFailure("BrandDetailViewController must conform to BrandManagementConfigurable")
        }

        // Localization for detail if supported
        if let detailLocalizationConfig = detailVC as? BrandManagementLocalizationConfigurable {
            let localization = SharedServices.shared.resolveLocalization()
            detailLocalizationConfig.configure(localization: localization)
        }

        // Pass selected item if detail supports it
        if let detailWithItem = detailVC as? BrandManagementDetailConfigurable {
            detailWithItem.setSelectedItem(item)
        }

        if let host = hostViewController {
            if let nav = host.navigationController {
                nav.pushViewController(detailVC, animated: true)
            } else {
                host.present(detailVC, animated: true, completion: nil)
            }
        }
    }
}