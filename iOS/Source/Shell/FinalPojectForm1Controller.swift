import UIKit
import Foundation

// MARK: - Lightweight DI

final class DIContainer {
    static let shared = DIContainer()
    private var registry: [String: () -> Any] = [:]

    func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        registry[String(describing: type)] = factory
    }

    func resolve<T>(_ type: T.Type) -> T? {
        guard let factory = registry[String(describing: type)] else { return nil }
        return factory() as? T
    }

    func clear() {
        registry.removeAll()
    }
}

// MARK: - Localization

extension Notification.Name {
    static let languageChanged = Notification.Name("LocalizationLanguageChanged")
}

// Simple RESX resource loader (Resources.en.resx, Resources.es.resx in app bundle)
final class ResourceLoader: NSObject, XMLParserDelegate {
    static let shared = ResourceLoader()
    private(set) var resources: [String: [String: String]] = [:] // lang -> [key: value]

    private var currentLang: String = "en"
    private var currentKey: String = ""
    private var currentValue: String = ""
    private var buildingValue: Bool = false
    private var tempDict: [String: String] = [:]

    private override init() {
        super.init()
        loadAllResources()
    }

    func loadAllResources() {
        resources.removeAll()
        // Scan for Resources.*.resx files in bundle
        let fm = FileManager.default
        guard let resourceURLs = Bundle.main.urls(forResourcesWithExtension: "resx", subdirectory: nil) else {
            return
        }
        for url in resourceURLs {
            let name = url.lastPathComponent // e.g., Resources.en.resx
            let parts = name.components(separatedBy: ".")
            guard parts.count >= 3 else { continue }
            // Expect Resources.{lang}.resx
            let langPart = parts[1]
            let langCode = langPart
            currentLang = langCode
            if var dict = resources[langCode] {
                // merge
                dict.merge(parseResx(at: url), uniquingKeysWith: { $1 })
                resources[langCode] = dict
            } else {
                resources[langCode] = parseResx(at: url)
            }
        }
        // Ensure en exists to avoid missing
        if resources["en"] == nil {
            resources["en"] = [:]
        }
    }

    private func parseResx(at url: URL) -> [String: String] {
        var result: [String: String] = [:]
        if let data = try? Data(contentsOf: url) {
            let parser = XMLParser(data: data)
            let delegate = ResxParserDelegate()
            parser.delegate = delegate
            if parser.parse() {
                result = delegate.parsed
            }
        }
        return result
    }

    func localized(forKey key: String, language: String) -> String? {
        return resources[language]?[key]
    }

    func languageExists(_ lang: String) -> Bool {
        return resources.keys.contains(lang)
    }

    // XML Parser Delegate
    private class ResxParserDelegate: NSObject, XMLParserDelegate {
        var parsed: [String: String] = [:]
        private var currentKey: String = ""
        private var collectingValue: Bool = false
        private var currentValue: String = ""

        func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName qName: String?, attributes: [String : String] = [:]) {
            if elementName == "data" {
                if let key = attributes["name"] {
                    currentKey = key
                }
            } else if elementName == "value" {
                collectingValue = true
                currentValue = ""
            }
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            if collectingValue {
                currentValue += string
            }
        }

        func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName qName: String?) {
            if elementName == "value" {
                collectingValue = false
            } else if elementName == "data" {
                parsed[currentKey] = currentValue
                currentKey = ""
                currentValue = ""
            }
        }
    }
}

// Protocol for modules to provide localization updates
protocol LocalizableModule {
    func updateLocalization()
}

// KPI Updatable
protocol KPIUpdatable {
    func updateKPIs(with data: [String: Any])
}

// Disposable for cleanup
protocol Disposable {
    func dispose()
}

// MARK: - Models and Repositories

enum UserRole {
    case admin
    case user
}

// Repositories Protocols
protocol ExpenseRepository {
    func getTotalExpenses() -> Double
}
protocol OrdersRepository {
    func getTotalOrders() -> Int
}
protocol UsersRepository {
    func getCurrentUserName() -> String
    func getCurrentUserRole() -> UserRole
}
protocol ProductsRepository {
    func getTotalProducts() -> Int
}
protocol MasterCategoriesRepository {
    func getCount() -> Int
}
protocol VendorsRepository {
    func getCount() -> Int
}
protocol ThirdCategoriesRepository {
    func getCount() -> Int
}

// In-Memory Implementations
final class InMemoryExpenseRepository: ExpenseRepository {
    func getTotalExpenses() -> Double { 1234.56 }
}
final class InMemoryOrdersRepository: OrdersRepository {
    func getTotalOrders() -> Int { 42 }
}
final class InMemoryUsersRepository: UsersRepository {
    func getCurrentUserName() -> String { "Alice Johnson" }
    func getCurrentUserRole() -> UserRole { .admin }
}
final class InMemoryProductsRepository: ProductsRepository {
    func getTotalProducts() -> Int { 128 }
}
final class InMemoryMasterCategoriesRepository: MasterCategoriesRepository {
    func getCount() -> Int { 7 }
}
final class InMemoryVendorsRepository: VendorsRepository {
    func getCount() -> Int { 5 }
}
final class InMemoryThirdCategoriesRepository: ThirdCategoriesRepository {
    func getCount() -> Int { 9 }
}

// Aggregated Repositories container
struct Repositories {
    let expense: ExpenseRepository
    let orders: OrdersRepository
    let users: UsersRepository
    let products: ProductsRepository
    let master: MasterCategoriesRepository
    let vendors: VendorsRepository
    let third: ThirdCategoriesRepository
}

// Mapper
protocol FillEntityMapper {
    func map(from: [String: Any]) -> [String: Any]
}
final class SimpleFillEntityMapper: FillEntityMapper {
    func map(from dict: [String: Any]) -> [String: Any] {
        return dict
    }
}

// MARK: - Module Controllers

final class DashboardModuleController: UIViewController, KPIUpdatable, LocalizableModule, Disposable {
    private let repos: Repositories
    private let mapper: FillEntityMapper
    private let kpiLabel: UILabel = UILabel()

    init(repos: Repositories, mapper: FillEntityMapper) {
        self.repos = repos
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.shared.localizedString(forKey: "dashboard_title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        displayInitialKPIs()
    }

    private func setupUI() {
        kpiLabel.translatesAutoresizingMaskIntoConstraints = false
        kpiLabel.textAlignment = .center
        kpiLabel.numberOfLines = 0
        kpiLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        view.addSubview(kpiLabel)

        NSLayoutConstraint.activate([
            kpiLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            kpiLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            kpiLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            kpiLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func displayInitialKPIs() {
        let exp = repos.expense.getTotalExpenses()
        let orders = repos.orders.getTotalOrders()
        kpiLabel.text = "KPIs\nExpenses: \(exp)\nOrders: \(orders)"
    }

    func updateKPIs(with data: [String: Any]) {
        let exp = repos.expense.getTotalExpenses()
        let orders = repos.orders.getTotalOrders()
        kpiLabel.text = "KPIs\nExpenses: \(exp)\nOrders: \(orders)"
    }

    func updateLocalization() {
        self.title = LocalizationManager.shared.localizedString(forKey: "dashboard_title")
    }

    func dispose() {
        // Cleanup if needed
    }
}

// Master Data Module
final class MasterDataModuleController: UIViewController, KPIUpdatable, LocalizableModule, Disposable {
    private let repos: Repositories
    private let mapper: FillEntityMapper
    private let infoLabel: UILabel = UILabel()

    init(repos: Repositories, mapper: FillEntityMapper) {
        self.repos = repos
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        displayInfo()
    }

    private func setupUI() {
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        infoLabel.textAlignment = .center
        infoLabel.numberOfLines = 0
        infoLabel.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        view.addSubview(infoLabel)

        NSLayoutConstraint.activate([
            infoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            infoLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            infoLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 16),
            infoLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -16)
        ])
    }

    private func displayInfo() {
        let masterCount = repos.master.getCount()
        let productCount = repos.products.getTotalProducts()
        infoLabel.text = "Master Data\nMasters: \(masterCount)\nProducts: \(productCount)"
    }

    func refreshKPIs(with data: [String: Any]) {
        displayInfo()
    }

    func updateLocalization() {
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    func dispose() {
    }
}

// Master Categories Module
final class MasterCategoriesModuleController: UIViewController, KPIUpdatable, LocalizableModule, Disposable {
    private let repos: Repositories
    private let mapper: FillEntityMapper

    init(repos: Repositories, mapper: FillEntityMapper) {
        self.repos = repos
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let label: UILabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "Master Categories"
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        updateKPIs(with: [:])
    }

    func updateKPIs(with data: [String: Any]) {
        // Could show KPI details
    }

    func updateLocalization() {
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
        label.text = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    func dispose() {
    }
}

// Vendors Module
final class VendorsModuleController: UIViewController, KPIUpdatable, LocalizableModule, Disposable {
    private let repos: Repositories
    private let mapper: FillEntityMapper

    init(repos: Repositories, mapper: FillEntityMapper) {
        self.repos = repos
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let label: UILabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "Vendors"
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        updateKPIs(with: [:])
    }

    func updateKPIs(with data: [String: Any]) {
        // KPI updates
    }

    func updateLocalization() {
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
        label.text = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    func dispose() {
    }
}

// Third Categories Module
final class ThirdCategoriesModuleController: UIViewController, KPIUpdatable, LocalizableModule, Disposable {
    private let repos: Repositories
    private let mapper: FillEntityMapper

    init(repos: Repositories, mapper: FillEntityMapper) {
        self.repos = repos
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private let label: UILabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.numberOfLines = 0
        label.text = "Third Categories"
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        updateKPIs(with: [:])
    }

    func updateKPIs(with data: [String: Any]) {
        // KPI updates
    }

    func updateLocalization() {
        self.title = LocalizationManager.shared.localizedString(forKey: "masterData_title")
        label.text = LocalizationManager.shared.localizedString(forKey: "masterData_title")
    }

    func dispose() {
    }
}

// MARK: - Shell Controller

final class FinalPojectForm1Controller: UIViewController {

    // DI and Localization
    private let di = DIContainer.shared
    private let localizationManager = LocalizationManager.shared

    // UI
    private var leftRailView: UIView!
    private var logoView: UIView!
    private var logoLabel: UILabel!
    private var navContainer: UIStackView!
    private var moduleHostView: UIView!
    private var topBarView: UIView!
    private var searchField: UITextField!
    private var currentUserLabel: UILabel!
    private var dateLabel: UILabel!
    private var statusLabel: UILabel!
    private var languageToggle: UISegmentedControl!

    // Navigation state
    private var moduleButtons: [String: UIButton] = [:] // key -> button
    private var currentModuleKey: String?
    private var currentModuleController: UIViewController?

    // Sub-navigation for Master Data
    private var masterGroupHeaderButton: UIButton!
    private var masterSubStack: UIStackView!
    private var masterCategoriesButton: UIButton!
    private var vendorsButton: UIButton!
    private var thirdCategoriesButton: UIButton!
    private var masterDataExpanded = false

    // Repositories for KPI aggregation
    private var sharedRepositories: Repositories?

    // KPI timer
    private var dateTimer: Timer?

    // Permissions
    private var currentUserRole: UserRole = .user

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .secondarySystemBackground
        configureDI()
        buildUI()
        subscribeLocalization()
        loadInitialModule()
        startDateTimeUpdates()
        showMessage("Shell loaded", isError: false)
    }

    deinit {
        dateTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }

    // DI wiring
    private func configureDI() {
        DIContainer.shared.clear()
        di.register(ExpenseRepository.self) { InMemoryExpenseRepository() }
        di.register(OrdersRepository.self) { InMemoryOrdersRepository() }
        di.register(UsersRepository.self) { InMemoryUsersRepository() }
        di.register(ProductsRepository.self) { InMemoryProductsRepository() }
        di.register(MasterCategoriesRepository.self) { InMemoryMasterCategoriesRepository() }
        di.register(VendorsRepository.self) { InMemoryVendorsRepository() }
        di.register(ThirdCategoriesRepository.self) { InMemoryThirdCategoriesRepository() }
        di.register(FillEntityMapper.self) { SimpleFillEntityMapper() }

        di.register(Repositories.self) {
            let expense = DIContainer.shared.resolve(ExpenseRepository.self)!
            let orders = DIContainer.shared.resolve(OrdersRepository.self)!
            let users = DIContainer.shared.resolve(UsersRepository.self)!
            let products = DIContainer.shared.resolve(ProductsRepository.self)!
            let master = DIContainer.shared.resolve(MasterCategoriesRepository.self)!
            let vendors = DIContainer.shared.resolve(VendorsRepository.self)!
            let third = DIContainer.shared.resolve(ThirdCategoriesRepository.self)!
            return Repositories(expense: expense, orders: orders, users: users, products: products, master: master, vendors: vendors, third: third)
        }

        // Pre-resolve to store in shell for quick access
        self.sharedRepositories = di.resolve(Repositories.self)

        // Current user role from users repo
        if let ur = DIContainer.shared.resolve(UsersRepository.self) {
            currentUserRole = ur.getCurrentUserRole()
        }
    }

    // UI Construction
    private func buildUI() {
        // Left Rail
        leftRailView = UIView()
        leftRailView.translatesAutoresizingMaskIntoConstraints = false
        leftRailView.backgroundColor = UIColor.systemGray6
        view.addSubview(leftRailView)

        // Top Bar
        topBarView = UIView()
        topBarView.translatesAutoresizingMaskIntoConstraints = false
        topBarView.backgroundColor = UIColor.systemBackground
        view.addSubview(topBarView)

        // Module Host
        moduleHostView = UIView()
        moduleHostView.translatesAutoresizingMaskIntoConstraints = false
        moduleHostView.backgroundColor = UIColor.systemBackground
        view.addSubview(moduleHostView)

        // Layout constraints
        NSLayoutConstraint.activate([
            leftRailView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            leftRailView.topAnchor.constraint(equalTo: view.topAnchor),
            leftRailView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            leftRailView.widthAnchor.constraint(equalToConstant: 240),

            topBarView.leadingAnchor.constraint(equalTo: leftRailView.trailingAnchor),
            topBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBarView.topAnchor.constraint(equalTo: view.topAnchor),
            topBarView.heightAnchor.constraint(equalToConstant: 60),

            moduleHostView.leadingAnchor.constraint(equalTo: leftRailView.trailingAnchor),
            moduleHostView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            moduleHostView.topAnchor.constraint(equalTo: topBarView.bottomAnchor),
            moduleHostView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Left rail content
        setupLeftRailContent()

        // Top bar content
        setupTopBar()

        // Status label at bottom
        statusLabel = UILabel()
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .center
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.textColor = .systemGreen
        statusLabel.isHidden = true
        view.addSubview(statusLabel)
        NSLayoutConstraint.activate([
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            statusLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -6)
        ])
    }

    private func setupLeftRailContent() {
        // Logo region
        let logoContainer = UIView()
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        leftRailView.addSubview(logoContainer)

        logoView = UIView()
        logoView.translatesAutoresizingMaskIntoConstraints = false
        logoView.backgroundColor = .systemBlue
        logoContainer.addSubview(logoView)

        logoLabel = UILabel()
        logoLabel.translatesAutoresizingMaskIntoConstraints = false
        logoLabel.text = "FinalPoject"
        logoLabel.textColor = .white
        logoLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        logoView.addSubview(logoLabel)

        // Nav container
        navContainer = UIStackView()
        navContainer.translatesAutoresizingMaskIntoConstraints = false
        navContainer.axis = .vertical
        navContainer.alignment = .fill
        navContainer.distribution = .fill
        navContainer.spacing = 6
        leftRailView.addSubview(navContainer)

        // Constraints
        NSLayoutConstraint.activate([
            logoContainer.topAnchor.constraint(equalTo: leftRailView.topAnchor, constant: 12),
            logoContainer.leadingAnchor.constraint(equalTo: leftRailView.leadingAnchor, constant: 12),
            logoContainer.trailingAnchor.constraint(equalTo: leftRailView.trailingAnchor, constant: -12),
            logoContainer.heightAnchor.constraint(equalToConstant: 60),

            logoView.leadingAnchor.constraint(equalTo: logoContainer.leadingAnchor),
            logoView.topAnchor.constraint(equalTo: logoContainer.topAnchor),
            logoView.trailingAnchor.constraint(equalTo: logoContainer.trailingAnchor),
            logoView.bottomAnchor.constraint(equalTo: logoContainer.bottomAnchor),

            logoLabel.centerXAnchor.constraint(equalTo: logoView.centerXAnchor),
            logoLabel.centerYAnchor.constraint(equalTo: logoView.centerYAnchor),

            navContainer.topAnchor.constraint(equalTo: logoContainer.bottomAnchor, constant: 12),
            navContainer.leadingAnchor.constraint(equalTo: leftRailView.leadingAnchor, constant: 12),
            navContainer.trailingAnchor.constraint(equalTo: leftRailView.trailingAnchor, constant: -12),
        ])

        // Dashboard button
        let dashboardBtn = UIButton(type: .system)
        dashboardBtn.translatesAutoresizingMaskIntoConstraints = false
        dashboardBtn.setTitle(localizationManager.localizedString(forKey: "dashboard"), for: .normal)
        dashboardBtn.contentHorizontalAlignment = .left
        dashboardBtn.tag = 0
        dashboardBtn.accessibilityIdentifier = "dashboard"
        dashboardBtn.addTarget(self, action: #selector(onModuleButtonTapped(_:)), for: .touchUpInside)
        dashboardBtn.setTitleColor(.label, for: .normal)
        dashboardBtn.heightAnchor.constraint(equalToConstant: 44).isActive = true
        moduleButtons["dashboard"] = dashboardBtn
        navContainer.addArrangedSubview(dashboardBtn)

        // Master Data group
        masterGroupHeaderButton = UIButton(type: .system)
        masterGroupHeaderButton.translatesAutoresizingMaskIntoConstraints = false
        masterGroupHeaderButton.setTitle(localizationManager.localizedString(forKey: "masterData"), for: .normal)
        masterGroupHeaderButton.contentHorizontalAlignment = .left
        masterGroupHeaderButton.addTarget(self, action: #selector(toggleMasterDataGroup), for: .touchUpInside)
        masterGroupHeaderButton.setTitleColor(.label, for: .normal)
        masterGroupHeaderButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        navContainer.addArrangedSubview(masterGroupHeaderButton)

        masterSubStack = UIStackView()
        masterSubStack.translatesAutoresizingMaskIntoConstraints = false
        masterSubStack.axis = .vertical
        masterSubStack.spacing = 6
        masterSubStack.isHidden = true
        navContainer.addArrangedSubview(masterSubStack)

        // Sub-items
        masterCategoriesButton = UIButton(type: .system)
        masterCategoriesButton.translatesAutoresizingMaskIntoConstraints = false
        masterCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        masterCategoriesButton.contentHorizontalAlignment = .left
        masterCategoriesButton.accessibilityIdentifier = "masterCategories"
        masterCategoriesButton.addTarget(self, action: #selector(onModuleButtonTapped(_:)), for: .touchUpInside)
        masterCategoriesButton.setTitleColor(.secondaryLabel, for: .normal)
        masterCategoriesButton.heightAnchor.constraint(equalToConstant: 38).isActive = true
        masterSubStack.addArrangedSubview(masterCategoriesButton)
        moduleButtons["masterCategories"] = masterCategoriesButton

        vendorsButton = UIButton(type: .system)
        vendorsButton.translatesAutoresizingMaskIntoConstraints = false
        vendorsButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        vendorsButton.contentHorizontalAlignment = .left
        vendorsButton.accessibilityIdentifier = "vendors"
        vendorsButton.addTarget(self, action: #selector(onModuleButtonTapped(_:)), for: .touchUpInside)
        vendorsButton.setTitleColor(.secondaryLabel, for: .normal)
        vendorsButton.heightAnchor.constraint(equalToConstant: 38).isActive = true
        masterSubStack.addArrangedSubview(vendorsButton)
        moduleButtons["vendors"] = vendorsButton

        thirdCategoriesButton = UIButton(type: .system)
        thirdCategoriesButton.translatesAutoresizingMaskIntoConstraints = false
        thirdCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        thirdCategoriesButton.contentHorizontalAlignment = .left
        thirdCategoriesButton.accessibilityIdentifier = "thirdCategories"
        thirdCategoriesButton.addTarget(self, action: #selector(onModuleButtonTapped(_:)), for: .touchUpInside)
        thirdCategoriesButton.setTitleColor(.secondaryLabel, for: .normal)
        thirdCategoriesButton.heightAnchor.constraint(equalToConstant: 38).isActive = true
        masterSubStack.addArrangedSubview(thirdCategoriesButton)
        moduleButtons["thirdCategories"] = thirdCategoriesButton

        // Permissions: hide master group if not admin
        if currentUserRole != .admin {
            masterGroupHeaderButton.isHidden = true
            masterSubStack.isHidden = true
            masterCategoriesButton.isHidden = true
            vendorsButton.isHidden = true
            thirdCategoriesButton.isHidden = true
        }

        // Ensure layout
        view.layoutIfNeeded()
        updateNavHighlight(for: "dashboard")
    }

    private func updateNavHighlight(for key: String) {
        for (k, btn) in moduleButtons {
            btn.backgroundColor = (k == key) ? UIColor.systemBlue.withAlphaComponent(0.15) : .clear
        }
        if key == "dashboard" || key == "masterCategories" || key == "vendors" || key == "thirdCategories" {
            // highlight the corresponding token
        }
    }

    @objc private func toggleMasterDataGroup() {
        masterDataExpanded.toggle()
        masterSubStack.isHidden = !masterDataExpanded
        // Update header color to reflect expansion
        masterGroupHeaderButton.backgroundColor = masterDataExpanded ? UIColor.systemBlue.withAlphaComponent(0.15) : .clear
    }

    private func setupTopBar() {
        // Search field
        searchField = UITextField()
        searchField.translatesAutoresizingMaskIntoConstraints = false
        searchField.borderStyle = .roundedRect
        searchField.placeholder = localizationManager.localizedString(forKey: "search_placeholder")
        topBarView.addSubview(searchField)

        // User label
        currentUserLabel = UILabel()
        currentUserLabel.translatesAutoresizingMaskIntoConstraints = false
        currentUserLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        topBarView.addSubview(currentUserLabel)

        // Date label
        dateLabel = UILabel()
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        dateLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        topBarView.addSubview(dateLabel)

        // Language switcher
        languageToggle = UISegmentedControl(items: ["EN","ES"])
        languageToggle.translatesAutoresizingMaskIntoConstraints = false
        languageToggle.selectedSegmentIndex = 0
        languageToggle.addTarget(self, action: #selector(onLanguageChanged(_:)), for: .valueChanged)
        topBarView.addSubview(languageToggle)

        // Layout
        NSLayoutConstraint.activate([
            searchField.leadingAnchor.constraint(equalTo: topBarView.leadingAnchor, constant: 12),
            searchField.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),
            searchField.widthAnchor.constraint(equalToConstant: 280),

            currentUserLabel.leadingAnchor.constraint(equalTo: searchField.trailingAnchor, constant: 12),
            currentUserLabel.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),

            dateLabel.leadingAnchor.constraint(equalTo: currentUserLabel.trailingAnchor, constant: 12),
            dateLabel.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor),

            languageToggle.trailingAnchor.constraint(equalTo: topBarView.trailingAnchor, constant: -12),
            languageToggle.centerYAnchor.constraint(equalTo: topBarView.centerYAnchor)
        ])

        // Initial user text
        if let repos = sharedRepositories {
            currentUserLabel.text = localizationManager.localizedString(forKey: "user_label") + ": " + repos.users.getCurrentUserName()
        } else {
            currentUserLabel.text = localizationManager.localizedString(forKey: "user_label") + ": Guest"
        }
        updateDateTimeLabel()
    }

    // Localization
    private func subscribeLocalization() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleLanguageChange), name: .languageChanged, object: nil)
    }

    @objc private func handleLanguageChange() {
        // Update shell UI texts
        searchField.placeholder = localizationManager.localizedString(forKey: "search_placeholder")
        if let btn = moduleButtons["dashboard"] {
            btn.setTitle(localizationManager.localizedString(forKey: "dashboard"), for: .normal)
        }
        masterGroupHeaderButton.setTitle(localizationManager.localizedString(forKey: "masterData"), for: .normal)
        masterCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        vendorsButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        thirdCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)

        self.title = localizationManager.localizedString(forKey: "dashboard_title")
        // Update current module if supports localization
        if let locable = currentModuleController as? LocalizableModule {
            locable.updateLocalization()
        }
        // Update module titles
        updateNavHighlight(for: currentModuleKey ?? "dashboard")
        // Update labels
        if let repos = sharedRepositories {
            currentUserLabel.text = localizationManager.localizedString(forKey: "user_label") + ": " + repos.users.getCurrentUserName()
        }
    }

    @objc private func onLanguageChanged(_ sender: UISegmentedControl) {
        let lang = sender.selectedSegmentIndex == 0 ? "en" : "es"
        LocalizationManager.shared.setLanguage(lang)
    }

    // Module loading
    private func loadInitialModule() {
        // Ensure DI wiring has repos
        if sharedRepositories == nil {
            sharedRepositories = di.resolve(Repositories.self)
        }
        showModule(moduleKey: "dashboard")
    }

    @objc private func onModuleButtonTapped(_ sender: UIButton) {
        guard let key = sender.accessibilityIdentifier else { return }
        // Only navigate to keys that exist
        showModule(moduleKey: key)
    }

    func showModule(moduleKey: String) {
        // Dispose current
        if let current = currentModuleController {
            if let disposable = current as? Disposable {
                disposable.dispose()
            }
            current.willMove(toParent: nil)
            current.view.removeFromSuperview()
            current.removeFromParent()
            currentModuleController = nil
        }

        // Ensure repos and mapper
        guard let repos = DIContainer.shared.resolve(Repositories.self),
              let mapper = DIContainer.shared.resolve(FillEntityMapper.self) else {
            showMessage("DI resolution failed", isError: true)
            return
        }
        self.sharedRepositories = repos

        let vc: UIViewController
        switch moduleKey {
        case "dashboard":
            vc = DashboardModuleController(repos: repos, mapper: mapper)
        case "masterData":
            vc = MasterDataModuleController(repos: repos, mapper: mapper)
        case "masterCategories":
            vc = MasterCategoriesModuleController(repos: repos, mapper: mapper)
        case "vendors":
            vc = VendorsModuleController(repos: repos, mapper: mapper)
        case "thirdCategories":
            vc = ThirdCategoriesModuleController(repos: repos, mapper: mapper)
        default:
            vc = DashboardModuleController(repos: repos, mapper: mapper)
        }

        addChild(vc)
        moduleHostView.addSubview(vc.view)
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            vc.view.topAnchor.constraint(equalTo: moduleHostView.topAnchor),
            vc.view.bottomAnchor.constraint(equalTo: moduleHostView.bottomAnchor),
            vc.view.leadingAnchor.constraint(equalTo: moduleHostView.leadingAnchor),
            vc.view.trailingAnchor.constraint(equalTo: moduleHostView.trailingAnchor)
        ])
        vc.didMove(toParent: self)
        currentModuleController = vc
        currentModuleKey = moduleKey
        refreshNavState(for: moduleKey)
        refreshKPIs()
        // Localization update
        if let mod = vc as? LocalizableModule {
            mod.updateLocalization()
        }
    }

    private func refreshNavState(for moduleKey: String) {
        for (key, btn) in moduleButtons {
            if key == moduleKey {
                btn.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
            } else {
                btn.backgroundColor = .clear
            }
        }
        // Ensure master group indicator remains visible
        if moduleKey == "masterCategories" || moduleKey == "vendors" || moduleKey == "thirdCategories" {
            masterDataExpanded = true
            masterSubStack.isHidden = false
            masterGroupHeaderButton.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
        }
    }

    // KPI refresh
    func refreshKPIs() {
        guard let module = currentModuleController as? KPIUpdatable,
              let repos = sharedRepositories else { return }
        let data: [String: Any] = [
            "expenseTotal": repos.expense.getTotalExpenses(),
            "orderTotal": repos.orders.getTotalOrders()
        ]
        module.updateKPIs(with: data)
        module.updateLocalization()
    }

    // Localization updates for shell and modules
    func updateLocalization() {
        // Propagate to current module
        if let current = currentModuleController {
            if let locable = current as? LocalizableModule {
                locable.updateLocalization()
            }
        }
        // Update shell titles
        if let btn = moduleButtons["dashboard"] {
            btn.setTitle(localizationManager.localizedString(forKey: "dashboard"), for: .normal)
        }
        masterGroupHeaderButton.setTitle(localizationManager.localizedString(forKey: "masterData"), for: .normal)
        masterCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        vendorsButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        thirdCategoriesButton.setTitle(localizationManager.localizedString(forKey: "masterData_title"), for: .normal)
        searchField.placeholder = localizationManager.localizedString(forKey: "search_placeholder")
        self.title = localizationManager.localizedString(forKey: "dashboard_title")
        // Update user label
        if let repos = sharedRepositories {
            currentUserLabel.text = localizationManager.localizedString(forKey: "user_label") + ": " + repos.users.getCurrentUserName()
        }
    }

    // Message / feedback
    func showMessage(_ text: String, isError: Bool) {
        statusLabel.text = text
        statusLabel.textColor = isError ? .systemRed : .systemGreen
        statusLabel.isHidden = false
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(hideStatus), object: nil)
        perform(#selector(hideStatus), with: nil, afterDelay: 3.0)
    }

    @objc private func hideStatus() {
        statusLabel.isHidden = true
    }

    private func startDateTimeUpdates() {
        updateDateTimeLabel()
        dateTimer = Timer.scheduledTimer(timeInterval: 60.0, target: self, selector: #selector(updateDateTimeLabel), userInfo: nil, repeats: true)
    }

    @objc private func updateDateTimeLabel() {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        dateLabel.text = formatter.string(from: Date())
    }
}

// MARK: - Localization accessors for shell (Variables used elsewhere in previous code)

extension FinalPojectForm1Controller {
    // Local helper to create localized string
    private func localized(_ key: String) -> String {
        localizationManager.localizedString(forKey: key)
    }
}