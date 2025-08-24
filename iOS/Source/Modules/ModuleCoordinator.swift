import UIKit

protocol ModuleLifecycle: AnyObject {
    func onWillAppear()
    func onWillDisappear()
}

protocol KPIUpdatable: AnyObject {
    func refreshKPIs()
}

protocol ModulePresenter: AnyObject {
    func setCurrentModule(viewController: UIViewController, metadata: ModuleCoordinator.ModuleMetadata?)
    func attachViewController(_ viewController: UIViewController)
}

protocol DependencyContainer {
    func resolveModuleViewController(for key: ModuleCoordinator.ModuleKey) -> UIViewController
}

final class DefaultDependencyContainer: DependencyContainer {
    func resolveModuleViewController(for key: ModuleCoordinator.ModuleKey) -> UIViewController {
        let vc = UIViewController()
        vc.view.backgroundColor = .systemBackground
        vc.title = key.rawValue

        let label = UILabel()
        label.text = "Module: \(key.rawValue)"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        vc.view.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: vc.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: vc.view.centerYAnchor)
        ])

        return vc
    }
}

final class ModuleCoordinator {
    enum ModuleKey: String {
        case Dashboard
        case MainCategoryEditor
        case AddProduct
        case MakeSale
        case SalesHistory
        case InvoiceReport
        case Expense
        case Users
        case BarCodeMaker
        case Settings
    }

    struct ModuleMetadata {
        let key: ModuleKey
        let title: String
    }

    private weak var mainShell: ModulePresenter?
    private var currentModuleVC: UIViewController?
    private var currentModuleKey: ModuleKey?
    private var moduleCache: [ModuleKey: UIViewController] = [:]
    private let container: DependencyContainer

    init(mainShell: ModulePresenter, container: DependencyContainer) {
        self.mainShell = mainShell
        self.container = container
    }

    func loadModule(moduleKey: ModuleKey) {
        // Dispose current module if any
        if let current = currentModuleVC {
            if let life = current as? ModuleLifecycle {
                life.onWillDisappear()
            }
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
            currentModuleVC = nil
            currentModuleKey = nil
        }

        // Obtain module VC (from cache or provider)
        let moduleVC: UIViewController
        if let cached = moduleCache[moduleKey] {
            moduleVC = cached
        } else {
            moduleVC = container.resolveModuleViewController(for: moduleKey)
            moduleCache[moduleKey] = moduleVC
        }

        // Prepare metadata and attach to MainShell
        let metadata = ModuleMetadata(key: moduleKey, title: titleForKey(moduleKey))
        mainShell?.setCurrentModule(viewController: moduleVC, metadata: metadata)

        // Attach as child to shell / embed into container
        mainShell?.attachViewController(moduleVC)

        // Track current
        currentModuleVC = moduleVC
        currentModuleKey = moduleKey

        // Notify lifecycle
        if let life = moduleVC as? ModuleLifecycle {
            life.onWillAppear()
        }

        // KPI update if Dashboard
        if moduleKey == .Dashboard, let kpiUpdatable = moduleVC as? KPIUpdatable {
            kpiUpdatable.refreshKPIs()
        }
    }

    func invalidateCache(for key: ModuleKey) {
        moduleCache.removeValue(forKey: key)
    }

    private func titleForKey(_ key: ModuleKey) -> String {
        switch key {
        case .Dashboard: return "Dashboard"
        case .MainCategoryEditor: return "Main Category Editor"
        case .AddProduct: return "Add Product"
        case .MakeSale: return "Make Sale"
        case .SalesHistory: return "Sales History"
        case .InvoiceReport: return "Invoice Report"
        case .Expense: return "Expense"
        case .Users: return "Users"
        case .BarCodeMaker: return "Bar Code Maker"
        case .Settings: return "Settings"
        }
    }
}