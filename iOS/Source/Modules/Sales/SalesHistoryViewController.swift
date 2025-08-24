package SalesHistory

import UIKit

struct Order {
    let id: String
    let date: Date
    let customerName: String
    let total: Double
    let status: String
    let productName: String
}

struct OrderFilter {
    var startDate: Date?
    var endDate: Date?
    var status: String?
    var customer: String?
    var product: String?
}

protocol OrdersRepo {
    func fetchOrders(filter: OrderFilter) -> [Order]
    func addOrder(_ order: Order)
    func updateOrder(_ order: Order)
    func deleteOrder(by id: String)
}

extension Notification.Name {
    static let OrdersUpdated = Notification.Name("OrdersUpdated")
}

final class InMemoryOrdersRepo: OrdersRepo {
    private var orders: [Order] = [
        Order(id: "ORD-1001",
              date: Date(),
              customerName: "Acme Corp",
              total: 199.99,
              status: "Completed",
              productName: "Widget A"),
        Order(id: "ORD-1002",
              date: Date().addingTimeInterval(-86400),
              customerName: "Globex",
              total: 129.50,
              status: "Pending",
              productName: "Widget B"),
        Order(id: "ORD-1003",
              date: Date().addingTimeInterval(-2 * 86400),
              customerName: "Initech",
              total: 455.00,
              status: "Cancelled",
              productName: "Widget C")
    ]

    func fetchOrders(filter: OrderFilter) -> [Order] {
        return orders.filter { o in
            if let start = filter.startDate, o.date < start { return false }
            if let end = filter.endDate, o.date > end { return false }
            if let status = filter.status, !status.isEmpty, o.status != status { return false }
            if let customer = filter.customer, !customer.isEmpty {
                if !o.customerName.lowercased().contains(customer.lowercased()) { return false }
            }
            if let product = filter.product, !product.isEmpty {
                if !o.productName.lowercased().contains(product.lowercased()) { return false }
            }
            return true
        }
    }

    func addOrder(_ order: Order) {
        orders.append(order)
        notify()
    }

    func updateOrder(_ order: Order) {
        if let idx = orders.firstIndex(where: { $0.id == order.id }) {
            orders[idx] = order
            notify()
        }
    }

    func deleteOrder(by id: String) {
        orders.removeAll { $0.id == id }
        notify()
    }

    private func notify() {
        NotificationCenter.default.post(name: .OrdersUpdated, object: nil)
    }
}

final class DIContainer {
    static let shared = DIContainer()
    var ordersRepo: OrdersRepo?
    private init() {}
    func resolveOrdersRepo() -> OrdersRepo {
        guard let repo = ordersRepo else {
            fatalError("OrdersRepo is not configured in DIContainer.")
        }
        return repo
    }
}

struct DisplayOrder {
    let id: String
    let dateText: String
    let customer: String
    let totalText: String
    let status: String
}

struct DisplayOrderMapper {
    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        return df
    }()

    private static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        return nf
    }()

    static func map(_ order: Order) -> DisplayOrder {
        let dateText = dateFormatter.string(from: order.date)
        let totalText = currencyFormatter.string(from: NSNumber(value: order.total)) ?? "\(order.total)"
        return DisplayOrder(
            id: order.id,
            dateText: dateText,
            customer: order.customerName,
            totalText: totalText,
            status: order.status
        )
    }
}

class SalesHistoryTableViewCell: UITableViewCell {
    private let dateLabel = UILabel()
    private let customerLabel = UILabel()
    private let totalLabel = UILabel()
    private let statusLabel = UILabel()
    private let stackView = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with displayOrder: DisplayOrder) {
        dateLabel.text = displayOrder.dateText
        customerLabel.text = displayOrder.customer
        totalLabel.text = displayOrder.totalText
        statusLabel.text = displayOrder.status
    }

    private func setup() {
        dateLabel.font = UIFont.preferredFont(forTextStyle: .body)
        customerLabel.font = UIFont.preferredFont(forTextStyle: .body)
        totalLabel.font = UIFont.preferredFont(forTextStyle: .body)
        statusLabel.font = UIFont.preferredFont(forTextStyle: .body)

        dateLabel.textAlignment = .left
        customerLabel.textAlignment = .left
        totalLabel.textAlignment = .center
        statusLabel.textAlignment = .left

        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .center
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        stackView.addArrangedSubview(dateLabel)
        stackView.addArrangedSubview(customerLabel)
        stackView.addArrangedSubview(totalLabel)
        stackView.addArrangedSubview(statusLabel)

        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8)
        ])
    }
}

final class SalesHistoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private var tableView: UITableView!
    private var displayOrders: [DisplayOrder] = []
    private var filter = OrderFilter()

    private var startDatePicker: UIDatePicker!
    private var endDatePicker: UIDatePicker!
    private var statusControl: UISegmentedControl!
    private var customerField: UITextField!
    private var productField: UITextField!

    private var repo: OrdersRepo {
        DIContainer.shared.resolveOrdersRepo()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        NotificationCenter.default.addObserver(self, selector: #selector(ordersUpdated(_:)), name: .OrdersUpdated, object: nil)
        loadOrders()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func ordersUpdated(_ notification: Notification) {
        loadOrders()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        let filterStack = UIStackView()
        filterStack.axis = .vertical
        filterStack.spacing = 8
        filterStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterStack)

        // Date pickers
        let dateStack = UIStackView()
        dateStack.axis = .horizontal
        dateStack.spacing = 8
        dateStack.distribution = .fillEqually
        dateStack.translatesAutoresizingMaskIntoConstraints = false

        startDatePicker = UIDatePicker()
        startDatePicker.datePickerMode = .date
        endDatePicker = UIDatePicker()
        endDatePicker.datePickerMode = .date

        dateStack.addArrangedSubview(startDatePicker)
        dateStack.addArrangedSubview(endDatePicker)
        filterStack.addArrangedSubview(dateStack)

        // Status
        statusControl = UISegmentedControl(items: ["All", "Pending", "Completed", "Cancelled"])
        filterStack.addArrangedSubview(statusControl)

        // Customer and Product
        let textStack = UIStackView()
        textStack.axis = .horizontal
        textStack.spacing = 8
        textStack.distribution = .fillEqually
        textStack.translatesAutoresizingMaskIntoConstraints = false

        customerField = UITextField()
        customerField.placeholder = "Customer"
        customerField.borderStyle = .roundedRect

        productField = UITextField()
        productField.placeholder = "Product"
        productField.borderStyle = .roundedRect

        textStack.addArrangedSubview(customerField)
        textStack.addArrangedSubview(productField)
        filterStack.addArrangedSubview(textStack)

        // Apply button
        let applyButton = UIButton(type: .system)
        applyButton.setTitle("Apply Filters", for: .normal)
        applyButton.addTarget(self, action: #selector(applyFilters), for: .touchUpInside)
        filterStack.addArrangedSubview(applyButton)

        // Table view
        tableView = UITableView()
        tableView.register(SalesHistoryTableViewCell.self, forCellReuseIdentifier: "OrderCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        // Constraints
        NSLayoutConstraint.activate([
            filterStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            filterStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            filterStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),

            tableView.topAnchor.constraint(equalTo: filterStack.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        // Navigation items
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(title: "Export", style: .plain, target: self, action: #selector(exportTapped)),
            UIBarButtonItem(title: "Print", style: .plain, target: self, action: #selector(printTapped))
        ]
    }

    private func loadOrders() {
        let orders = repo.fetchOrders(filter: filter)
        displayOrders = orders.map { DisplayOrderMapper.map($0) }
        tableView.reloadData()
    }

    @objc private func applyFilters() {
        filter.startDate = startDatePicker?.date
        filter.endDate = endDatePicker?.date
        switch statusControl.selectedSegmentIndex {
        case 1:
            filter.status = "Pending"
        case 2:
            filter.status = "Completed"
        case 3:
            filter.status = "Cancelled"
        default:
            filter.status = nil
        }
        filter.customer = customerField?.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        filter.product = productField?.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        loadOrders()
    }

    @objc private func exportTapped() {
        let alert = UIAlertController(title: "Export", message: "Export not implemented in this prototype.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func printTapped() {
        let alert = UIAlertController(title: "Print", message: "Print not implemented in this prototype.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayOrders.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "OrderCell", for: indexPath) as? SalesHistoryTableViewCell else {
            return UITableViewCell()
        }
        let displayOrder = displayOrders[indexPath.row]
        cell.configure(with: displayOrder)
        return cell
    }

    // UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}