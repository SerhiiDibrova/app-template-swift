import UIKit

struct Order {
    let id: String
    let date: Date
    let status: String
    let total: Double
}

protocol OrdersDataProvider: AnyObject {
    func fetchOrders() -> [Order]
}

final class OrdersViewController: UIViewController {

    private static let cellIdentifier = "OrderCell"
    private static let sharedDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()

    private static let sharedCurrencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        return nf
    }()

    // Lightweight cell with subtitle style
    final class OrderTableViewCell: UITableViewCell {
        override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }

    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyStateContainer = UIView()
    private let placeholderLabel = UILabel()

    weak var dataProvider: OrdersDataProvider?

    private var orders: [Order] = []

    init(dataProvider: OrdersDataProvider? = nil) {
        self.dataProvider = dataProvider
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        tableView.dataSource = nil
        tableView.delegate = nil
    }

    // Public API for DI
    func configure(with provider: OrdersDataProvider?) {
        self.dataProvider = provider
        loadData()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
    }

    // MARK: - UI Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // Localization-driven navigation title
        navigationItem.title = NSLocalizedString("Orders_Title", comment: "Orders screen title")

        // Table view
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(OrderTableViewCell.self, forCellReuseIdentifier: Self.cellIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)

        // Empty state placeholder (overlay)
        emptyStateContainer.translatesAutoresizingMaskIntoConstraints = false
        emptyStateContainer.isUserInteractionEnabled = false
        view.addSubview(emptyStateContainer)

        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.textAlignment = .center
        placeholderLabel.numberOfLines = 0
        placeholderLabel.textColor = .secondaryLabel
        placeholderLabel.font = UIFont.preferredFont(forTextStyle: .body)
        placeholderLabel.text = NSLocalizedString("Orders_NoData", comment: "No orders placeholder")

        emptyStateContainer.addSubview(placeholderLabel)

        // Constraints
        NSLayoutConstraint.activate([
            // Table view fills the hosting area
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            // Empty state overlay fills the same area as the table
            emptyStateContainer.topAnchor.constraint(equalTo: tableView.topAnchor),
            emptyStateContainer.bottomAnchor.constraint(equalTo: tableView.bottomAnchor),
            emptyStateContainer.leadingAnchor.constraint(equalTo: tableView.leadingAnchor),
            emptyStateContainer.trailingAnchor.constraint(equalTo: tableView.trailingAnchor),

            // Center the placeholder in the overlay
            placeholderLabel.centerXAnchor.constraint(equalTo: emptyStateContainer.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: emptyStateContainer.centerYAnchor),
            placeholderLabel.leadingAnchor.constraint(greaterThanOrEqualTo: emptyStateContainer.leadingAnchor, constant: 16),
            placeholderLabel.trailingAnchor.constraint(lessThanOrEqualTo: emptyStateContainer.trailingAnchor, constant: -16)
        ])
    }

    private func loadData() {
        if let provider = dataProvider {
            orders = provider.fetchOrders()
        } else {
            orders = []
        }
        refreshUI()
    }

    private func refreshUI() {
        let hasData = !orders.isEmpty
        tableView.isHidden = false
        emptyStateContainer.isHidden = hasData
        tableView.reloadData()
    }
}

extension OrdersViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orders.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: Self.cellIdentifier, for: indexPath) as! OrderTableViewCell

        let order = orders[indexPath.row]

        // Localized prefix for order id
        let orderPrefix = NSLocalizedString("Order_Prefix", comment: "Prefix for order id")
        // Localized status text, assuming statuses are provided as localization keys
        let statusText = NSLocalizedString(order.status, comment: "Order status")

        // Date and currency formatting
        let dateStr = Self.sharedDateFormatter.string(from: order.date)
        let currencyStr = Self.sharedCurrencyFormatter.string(from: NSNumber(value: order.total)) ?? "\(order.total)"

        cell.textLabel?.text = "\(orderPrefix)\(order.id) • \(dateStr) • \(statusText)"
        cell.detailTextLabel?.text = currencyStr
        cell.selectionStyle = .none

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        // Host can handle navigation or actions; currently no-op
    }
}