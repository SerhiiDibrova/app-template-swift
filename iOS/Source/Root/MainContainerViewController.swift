import UIKit

class MainContainerViewController: UIViewController {

    private static let LastVisibleViewNameKey = "LastVisibleViewName"

    private var currentViewController: UIViewController?
    private var isLoadingView = false
    private let contentHostView = UIView()

    public var testViewFactory: ((UIViewController.Type) -> UIViewController?)?

    private var lastSelectedViewType: UIViewController.Type?

    private enum VisibleViewKey: String {
        case dashboard = "Dashboard"
        case exp = "Exp"
        case orders = "Orders"

        var type: UIViewController.Type {
            switch self {
            case .dashboard:
                return DashboardViewController.self
            case .exp:
                return ExpViewController.self
            case .orders:
                return OrdersViewController.self
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupContentHostView()
        let lastName = UserDefaults.standard.string(forKey: Self.LastVisibleViewNameKey)
        let startupType = resolveViewType(from: lastName) ?? DashboardViewController.self
        ShowView(viewType: startupType)
    }

    private func setupContentHostView() {
        contentHostView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(contentHostView)
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            contentHostView.topAnchor.constraint(equalTo: guide.topAnchor),
            contentHostView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            contentHostView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            contentHostView.trailingAnchor.constraint(equalTo: guide.trailingAnchor)
        ])
        contentHostView.backgroundColor = UIColor.systemBackground
    }

    private func resolveViewType(from name: String?) -> UIViewController.Type? {
        guard let name = name, let key = VisibleViewKey(rawValue: name) else { return nil }
        return key.type
    }

    public func ShowView(viewType: UIViewController.Type?) {
        guard !isLoadingView, let type = viewType else { return }

        // If already showing the requested type, do nothing
        if let current = currentViewController, type(of: current) == type {
            return
        }

        isLoadingView = true
        defer { isLoadingView = false }

        if let current = currentViewController {
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
            currentViewController = nil
        }

        let viewInstance: UIViewController
        if let factory = testViewFactory?(type) {
            // Factory must return a valid UIViewController
            guard let instance = factory as UIViewController? else {
                renderErrorPlaceholder()
                logError("Factory for \(type) did not return a UIViewController.")
                return
            }
            viewInstance = instance
        } else {
            // Instantiate via parameterless constructor
            viewInstance = type.init(nibName: nil, bundle: nil)
        }

        // Attach as child
        addChild(viewInstance)
        contentHostView.addSubview(viewInstance.view)
        viewInstance.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            viewInstance.view.topAnchor.constraint(equalTo: contentHostView.topAnchor),
            viewInstance.view.bottomAnchor.constraint(equalTo: contentHostView.bottomAnchor),
            viewInstance.view.leadingAnchor.constraint(equalTo: contentHostView.leadingAnchor),
            viewInstance.view.trailingAnchor.constraint(equalTo: contentHostView.trailingAnchor)
        ])
        viewInstance.didMove(toParent: self)
        currentViewController = viewInstance

        // Persist last visible view for next startup
        if let key = keyForType(type) {
            UserDefaults.standard.set(key.rawValue, forKey: Self.LastVisibleViewNameKey)
        }

        updateSelectedNavItem(for: type)
    }

    private func keyForType(_ type: UIViewController.Type) -> VisibleViewKey? {
        if type == DashboardViewController.self {
            return .dashboard
        } else if type == ExpViewController.self {
            return .exp
        } else if type == OrdersViewController.self {
            return .orders
        } else {
            return nil
        }
    }

    private func renderErrorPlaceholder() {
        contentHostView.subviews.forEach { $0.removeFromSuperview() }

        let label = UILabel()
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = UIColor.label
        label.text = NSLocalizedString("UnableToLoadView", comment: "Unable to load view")
        label.translatesAutoresizingMaskIntoConstraints = false

        contentHostView.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: contentHostView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: contentHostView.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: contentHostView.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(lessThanOrEqualTo: contentHostView.trailingAnchor, constant: -16)
        ])
    }

    private func logError(_ message: String) {
        print("[MainContainerViewController] \(message)")
    }

    private func updateSelectedNavItem(for type: UIViewController.Type) {
        lastSelectedViewType = type
        // In a full implementation, update UI highlight state here
    }

    @objc func onDashboardNavTapped() {
        guard !isLoadingView else { return }
        if currentViewController is DashboardViewController {
            updateSelectedNavItem(for: DashboardViewController.self)
            return
        }
        ShowView(viewType: DashboardViewController.self)
    }

    @objc func onExpNavTapped() {
        guard !isLoadingView else { return }
        if currentViewController is ExpViewController {
            updateSelectedNavItem(for: ExpViewController.self)
            return
        }
        ShowView(viewType: ExpViewController.self)
    }

    @objc func onOrdersNavTapped() {
        guard !isLoadingView else { return }
        if currentViewController is OrdersViewController {
            updateSelectedNavItem(for: OrdersViewController.self)
            return
        }
        ShowView(viewType: OrdersViewController.self)
    }
}