import UIKit

protocol ModuleProtocol {
    var displayTitle: String? { get }
    func onWillAppear()
    func onWillDisappear()
}
extension ModuleProtocol {
    var displayTitle: String? { return nil }
    func onWillAppear() {}
    func onWillDisappear() {}
}

protocol KPIRefreshable {
    func refreshKPIs()
}

extension Notification.Name {
    static let themeDidChange = Notification.Name("ThemeDidChangeNotification")
    static let localeDidChange = Notification.Name("LocaleDidChangeNotification")
}

protocol SidebarNavigationDelegate: AnyObject {
    func didSelectModule(withKey key: ModuleCoordinator.ModuleKey)
}

class MainShellViewController: UIViewController {
    private let sidebarView: SidebarNavigationView
    private let topBarView: TopBarView
    private let moduleViewerContainer: UIView
    private let moduleCoordinator: ModuleCoordinator

    private var currentModuleController: (UIViewController & ModuleProtocol)?
    private var themeObserver: NSObjectProtocol?
    private var localeObserver: NSObjectProtocol?

    init(coordinator: ModuleCoordinator) {
        self.moduleCoordinator = coordinator
        self.sidebarView = SidebarNavigationView()
        self.topBarView = TopBarView()
        self.moduleViewerContainer = UIView()
        super.init(nibName: nil, bundle: nil)
        self.sidebarView.delegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        if let observer = themeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = localeObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        applyTheme()
        bindThemeAndLocalization()
    }

    private func setupViews() {
        view.addSubview(sidebarView)
        view.addSubview(topBarView)
        view.addSubview(moduleViewerContainer)

        sidebarView.translatesAutoresizingMaskIntoConstraints = false
        topBarView.translatesAutoresizingMaskIntoConstraints = false
        moduleViewerContainer.translatesAutoresizingMaskIntoConstraints = false

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            sidebarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sidebarView.topAnchor.constraint(equalTo: guide.topAnchor),
            sidebarView.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            sidebarView.widthAnchor.constraint(equalToConstant: 280),

            topBarView.leadingAnchor.constraint(equalTo: sidebarView.trailingAnchor),
            topBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBarView.topAnchor.constraint(equalTo: guide.topAnchor),
            topBarView.heightAnchor.constraint(equalToConstant: 64),

            moduleViewerContainer.leadingAnchor.constraint(equalTo: sidebarView.trailingAnchor),
            moduleViewerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            moduleViewerContainer.topAnchor.constraint(equalTo: topBarView.bottomAnchor),
            moduleViewerContainer.bottomAnchor.constraint(equalTo: guide.bottomAnchor)
        ])
        moduleViewerContainer.backgroundColor = .systemBackground
    }

    private func bindThemeAndLocalization() {
        themeObserver = NotificationCenter.default.addObserver(forName: .themeDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.applyTheme()
        }
        localeObserver = NotificationCenter.default.addObserver(forName: .localeDidChange, object: nil, queue: .main) { [weak self] _ in
            self?.applyLocalization()
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        applyTheme()
    }

    private func applyTheme() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        view.backgroundColor = isDark ? .black : .white
        sidebarView.backgroundColor = isDark ? UIColor.darkGray : UIColor.systemGray6
        moduleViewerContainer.backgroundColor = isDark ? UIColor.black : UIColor.systemBackground
        topBarView.updateTheme(isDark: isDark)
        sidebarView.updateTheme(isDark: isDark)
    }

    private func applyLocalization() {
        topBarView.rebindLocalization()
        sidebarView.rebindLocalization()
    }

    func loadModule(moduleKey: ModuleCoordinator.ModuleKey) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            if let current = self.currentModuleController {
                current.willMove(toParent: nil)
                current.view.removeFromSuperview()
                current.removeFromParent()
                current.onWillDisappear()
            }

            guard let newVC = self.moduleCoordinator.moduleViewController(forKey: moduleKey) as? (UIViewController & ModuleProtocol) else {
                self.currentModuleController = nil
                self.topBarView.updateTitle(nil)
                return
            }

            self.addChild(newVC)
            newVC.view.translatesAutoresizingMaskIntoConstraints = false
            self.moduleViewerContainer.addSubview(newVC.view)
            NSLayoutConstraint.activate([
                newVC.view.leadingAnchor.constraint(equalTo: self.moduleViewerContainer.leadingAnchor),
                newVC.view.trailingAnchor.constraint(equalTo: self.moduleViewerContainer.trailingAnchor),
                newVC.view.topAnchor.constraint(equalTo: self.moduleViewerContainer.topAnchor),
                newVC.view.bottomAnchor.constraint(equalTo: self.moduleViewerContainer.bottomAnchor)
            ])
            newVC.didMove(toParent: self)

            self.currentModuleController = newVC

            newVC.onWillAppear()

            if let title = newVC.displayTitle {
                self.topBarView.updateTitle(title)
            } else {
                self.topBarView.updateTitle(nil)
            }

            if let refresher = newVC as? KPIRefreshable {
                refresher.refreshKPIs()
            }
        }
    }
}

extension MainShellViewController: SidebarNavigationDelegate {
    func didSelectModule(withKey key: ModuleCoordinator.ModuleKey) {
        loadModule(moduleKey: key)
    }
}