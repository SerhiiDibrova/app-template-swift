import UIKit

protocol BrandRepository { }

protocol BrandEntityMapper { }

typealias FillEntityMapper = BrandEntityMapper

protocol BrandListConfigurable: AnyObject {
    var repository: BrandRepository? { get set }
    var mapper: FillEntityMapper? { get set }
}

protocol BrandDetailConfigurable: AnyObject {
    var repository: BrandRepository? { get set }
    var mapper: FillEntityMapper? { get set }
}

protocol BrandListDelegate: AnyObject {
    func didSelectBrand(withId id: String)
}

protocol BrandManagementCoordinator: AnyObject {
    func navigateToBrandDetail(withId id: String)
    func showBrandList()
}

class BrandManagementViewController: UIViewController {

    private let repository: BrandRepository
    private let mapper: FillEntityMapper
    private weak var coordinator: BrandManagementCoordinator?

    private let statusLabel = UILabel()

    private let listController: BrandListViewController
    private let detailController: BrandDetailViewController

    private let stackView = UIStackView()
    private let listContainer = UIView()
    private let detailContainer = UIView()

    init(repository: BrandRepository, mapper: FillEntityMapper, coordinator: BrandManagementCoordinator? = nil) {
        self.repository = repository
        self.mapper = mapper
        self.coordinator = coordinator

        // Instantiate child controllers
        self.listController = BrandListViewController()
        self.detailController = BrandDetailViewController()

        super.init(nibName: nil, bundle: nil)

        // Dependency injection for child controllers
        if var configurableList = listController as? BrandListConfigurable {
            configurableList.repository = repository
            configurableList.mapper = mapper
        } else {
            // If not conforming yet, set properties directly if available
            listController.repository = repository
            listController.mapper = mapper
        }

        if var configurableDetail = detailController as? BrandDetailConfigurable {
            configurableDetail.repository = repository
            configurableDetail.mapper = mapper
        } else {
            detailController.repository = repository
            detailController.mapper = mapper
        }

        // Wire communication
        listController.delegate = self
        listController.onRefreshNeeded = { [weak self] in
            self?.refreshList()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        setupLayout()
        updateStatus(NSLocalizedString("Brand management loaded", comment: "Status"))
        // Initially show a default state if needed
        if let firstId = (listController.brands.first?.id) {
            detailController.displayBrand(withId: firstId)
        }
    }

    private func setupLayout() {
        stackView.axis = traitCollection.horizontalSizeClass == .regular ? .horizontal : .vertical
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.spacing = 0

        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        listContainer.translatesAutoresizingMaskIntoConstraints = false
        detailContainer.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(listContainer)
        stackView.addArrangedSubview(detailContainer)

        // Add child controllers
        addChildController(listController, into: listContainer)
        addChildController(detailController, into: detailContainer)

        // Status bar / banner
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .center
        statusLabel.font = UIFont.systemFont(ofSize: 13, weight: .medium)
        statusLabel.numberOfLines = 0
        statusLabel.backgroundColor = UIColor.systemBackground
        statusLabel.textColor = .label
        view.addSubview(statusLabel)

        // Constraints
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: guide.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: statusLabel.topAnchor),

            statusLabel.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            statusLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor),
            statusLabel.heightAnchor.constraint(equalToConstant: 32)
        ])
    }

    private func addChildController(_ child: UIViewController, into container: UIView) {
        addChild(child)
        container.addSubview(child.view)
        child.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.view.topAnchor.constraint(equalTo: container.topAnchor),
            child.view.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            child.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            child.view.trailingAnchor.constraint(equalTo: container.trailingAnchor)
        ])
        child.didMove(toParent: self)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        let newAxis: NSLayoutConstraint.Axis = traitCollection.horizontalSizeClass == .regular ? .horizontal : .vertical
        if stackView.axis != newAxis {
            stackView.axis = newAxis
        }
    }

    func updateStatus(_ text: String, color: UIColor? = nil) {
        DispatchQueue.main.async {
            self.statusLabel.text = text
            self.statusLabel.textColor = color ?? .label
        }
    }

    func showError(_ error: Error) {
        updateStatus(String(format: NSLocalizedString("Error: %@", comment: "Error status"), error.localizedDescription), color: .red)
    }

    func refreshList() {
        listController.refreshList()
        updateStatus(NSLocalizedString("Brand list refreshed", comment: "Status"))
    }

    deinit {
        // No NotificationCenter observers to remove in this implementation
    }
}

// MARK: - BrandListViewController Implementation

class BrandListViewController: UIViewController {

    // DI
    var repository: BrandRepository?
    var mapper: FillEntityMapper?

    weak var delegate: BrandListDelegate?
    var onRefreshNeeded: (() -> Void)?

    // Simple mock data for demonstration
    struct BrandItem {
        let id: String
        let name: String
    }
    var brands: [BrandItem] = [
        BrandItem(id: "1", name: "Alpha"),
        BrandItem(id: "2", name: "Beta"),
        BrandItem(id: "3", name: "Gamma")
    ]

    private let tableView = UITableView(frame: .zero, style: .plain)

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "BrandCell")

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    func refreshList() {
        // In a real implementation, fetch from repository using mapper
        // For this mock, we simply reload data
        tableView.reloadData()
        onRefreshNeeded?()
    }
}

extension BrandListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        brands.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "BrandCell", for: indexPath)
        let item = brands[indexPath.row]
        cell.textLabel?.text = item.name
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let item = brands[indexPath.row]
        delegate?.didSelectBrand(withId: item.id)
    }
}

extension BrandListViewController: BrandListConfigurable {
    var repository: BrandRepository? {
        get { return nil }
        set { /* no-op in mock */ }
    }
    var mapper: FillEntityMapper? {
        get { return nil }
        set { /* no-op in mock */ }
    }
}

// MARK: - BrandDetailViewController Implementation

class BrandDetailViewController: UIViewController {

    var repository: BrandRepository?
    var mapper: FillEntityMapper?

    private var currentBrandId: String?

    private let infoLabel = UILabel()

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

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

    func displayBrand(withId id: String) {
        currentBrandId = id
        let text = String(format: NSLocalizedString("Brand details for ID %@", comment: "Brand detail display"), id)
        infoLabel.text = text
    }
}

extension BrandDetailViewController: BrandDetailConfigurable {
    var repository: BrandRepository? {
        get { return nil }
        set { /* no-op in mock */ }
    }

    var mapper: FillEntityMapper? {
        get { return nil }
        set { /* no-op in mock */ }
    }
}

// MARK: - BrandManagementViewController Conformance

extension BrandManagementViewController: BrandListDelegate {
    func didSelectBrand(withId id: String) {
        detailController.displayBrand(withId: id)
        let message = String(format: NSLocalizedString("Displaying brand %@", comment: "Status"), id)
        (self as BrandManagementViewController).updateStatus(message)
    }
}

// MARK: - Minimal app-wide helpers (for clean compilation in isolation)

extension BrandManagementViewController {
    func updateStatus(_ text: String) {
        // Forward to internal status label with a default color
        DispatchQueue.main.async {
            self.statusLabel.text = text
            self.statusLabel.textColor = .label
        }
    }

    func refreshListIfNeeded() {
        listController.refreshList()
        updateStatus(NSLocalizedString("Brand list refreshed", comment: "Status"))
    }
}