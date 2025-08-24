package SalesHistoryModule
import UIKit
import Foundation

struct Order: Identifiable {
    let id: String
    let date: Date
    let customerName: String
    let total: Double
    let status: String?
}

protocol OrdersRepo {
    func fetchAllOrders() -> [Order]
    func createOrder(_ order: Order)
    func updateOrder(_ order: Order)
    func deleteOrder(_ order: Order)
}

struct SalesHistoryRow {
    let title: String
    let detail: String?
    let orderId: String
}

protocol FillEntityMapperProtocol {
    associatedtype Domain
    associatedtype ViewModel
    func map(_ domain: Domain) -> ViewModel
}

final class AnyFillEntityMapper<D, V> {
    private let _map: (D) -> V

    init<M: FillEntityMapperProtocol>(mapper: M) where M.Domain == D, M.ViewModel == V {
        self._map = mapper.map
    }

    func map(_ domain: D) -> V {
        return _map(domain)
    }
}

protocol SalesHistoryModuleKPIReloader: AnyObject {
    func refreshKPIs()
}

final class OrderToSalesHistoryRowMapper: FillEntityMapperProtocol {
    typealias Domain = Order
    typealias ViewModel = SalesHistoryRow

    private let currencyFormatter: NumberFormatter
    private let dateFormatter: DateFormatter

    init() {
        currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.locale = Locale.current

        dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
    }

    func map(_ domain: Order) -> SalesHistoryRow {
        let title = String(format: NSLocalizedString("Order %@", comment: "Order title format"), domain.id)
        let dateStr = dateFormatter.string(from: domain.date)
        let totalStr = currencyFormatter.string(from: NSNumber(value: domain.total)) ?? "\(domain.total)"
        var detailParts: [String] = [domain.customerName, dateStr, totalStr]
        if let status = domain.status {
            detailParts.append(status)
        }
        let detail = detailParts.joined(separator: " • ")
        return SalesHistoryRow(title: title, detail: detail, orderId: domain.id)
    }
}

final class SalesHistoryCell: UITableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: .subtitle, reuseIdentifier: reuseIdentifier)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class SalesHistoryModuleController: UIViewController, UITableViewDataSource, UITableViewDelegate, SalesHistoryModuleKPIReloader {

    private let repo: OrdersRepo
    private let mapper: AnyFillEntityMapper<Order, SalesHistoryRow>
    private var tableView: UITableView!

    private var orders: [Order] = []
    private var rows: [SalesHistoryRow] = []

    private var isDismissed: Bool = false
    var onModuleDismiss: (() -> Void)?

    private init(repo: OrdersRepo, mapper: AnyFillEntityMapper<Order, SalesHistoryRow>) {
        self.repo = repo
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .fullScreen
    }

    static func createModule(repo: OrdersRepo, mapper: AnyFillEntityMapper<Order, SalesHistoryRow>) -> SalesHistoryModuleController {
        return SalesHistoryModuleController(repo: repo, mapper: mapper)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor.systemBackground
        setupUI()
        loadData()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isMovingFromParent || isBeingDismissed {
            tableView?.dataSource = nil
            tableView?.delegate = nil
            isDismissed = true
            onModuleDismiss?()
        }
    }

    // CRUD hooks (integrated with repo)
    func createOrder(_ order: Order) {
        repo.createOrder(order)
        loadData()
    }

    func updateOrder(_ order: Order) {
        repo.updateOrder(order)
        loadData()
    }

    func deleteOrder(_ order: Order) {
        repo.deleteOrder(order)
        loadData()
    }

    func refreshKPIs() {
        loadData()
    }

    private func setupUI() {
        self.title = NSLocalizedString("Sales History", comment: "Title for Sales History module")

        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)
        tableView.register(SalesHistoryCell.self, forCellReuseIdentifier: "OrderCell")

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func loadData() {
        let fetchedOrders = repo.fetchAllOrders()
        self.orders = fetchedOrders
        self.rows = orders.map { mapper.map($0) }
        tableView?.reloadData()
    }

    // UITableViewDataSource
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return rows.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "OrderCell", for: indexPath) as! SalesHistoryCell
        let row = rows[indexPath.row]
        cell.textLabel?.text = row.title
        cell.detailTextLabel?.text = row.detail
        cell.selectionStyle = .none
        return cell
    }

    // UITableViewDelegate
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}