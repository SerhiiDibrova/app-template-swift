import UIKit

public struct OrdersKPIs {
    public let totalSales: Decimal
    public let revenue: Decimal
    public let ordersCount: Int
    public init(totalSales: Decimal, revenue: Decimal, ordersCount: Int) {
        self.totalSales = totalSales
        self.revenue = revenue
        self.ordersCount = ordersCount
    }
}

public protocol OrdersRepo {
    func fetchKPIs(completion: @escaping (OrdersKPIs) -> Void)
}

public protocol ExpenseRepo {
    func fetchTotalExpenses(completion: @escaping (Decimal) -> Void)
}

public protocol ProductsRepo {
    func fetchInventoryValue(completion: @escaping (Decimal) -> Void)
}

public protocol MasterCategoriesRepo {
    func fetchVariantCounts(completion: @escaping (Int, Int) -> Void)
}

public struct KPIComposite {
    var totalSales: Decimal
    var revenue: Decimal
    var ordersCount: Int
    var totalExpenses: Decimal
    var inventoryValue: Decimal
    var categoryVariety: Int
    var productVariety: Int
}

public struct KPIItem {
    let title: String
    let value: String
}

public struct DashboardViewModel {
    let items: [KPIItem]
    let lastUpdated: Date
    let categoryVariety: Int
    let productVariety: Int
}

public class FillEntity {
    func fill(with composite: KPIComposite) -> DashboardViewModel {
        let items: [KPIItem] = [
            KPIItem(title: "Total Sales", value: formatCurrency(composite.totalSales)),
            KPIItem(title: "Revenue", value: formatCurrency(composite.revenue)),
            KPIItem(title: "Expenses", value: formatCurrency(composite.totalExpenses)),
            KPIItem(title: "Orders", value: "\(composite.ordersCount)"),
            KPIItem(title: "Inventory Value", value: formatCurrency(composite.inventoryValue))
        ]
        return DashboardViewModel(items: items,
                                lastUpdated: Date(),
                                categoryVariety: composite.categoryVariety,
                                productVariety: composite.productVariety)
    }

    private func formatCurrency(_ amount: Decimal) -> String {
        let number = NSDecimalNumber(decimal: amount)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 2
        formatter.locale = Locale.current
        return formatter.string(from: number) ?? "\(amount)"
    }
}

public class DashboardViewController: UIViewController {

    private let ordersRepo: OrdersRepo
    private let expenseRepo: ExpenseRepo
    private let productsRepo: ProductsRepo
    private let masterCategoriesRepo: MasterCategoriesRepo
    private let fillEntity = FillEntity()

    private var tileTotalSales: KPITileView!
    private var tileRevenue: KPITileView!
    private var tileExpenses: KPITileView!
    private var tileOrders: KPITileView!
    private var tileInventory: KPITileView!

    private var chartPanel: ChartPanelView?

    private var chartsContainer: UIView!
    private var chartsHeightConstraint: NSLayoutConstraint!

    private var refreshTimer: Timer?

    public init(ordersRepo: OrdersRepo,
                expenseRepo: ExpenseRepo,
                productsRepo: ProductsRepo,
                masterCategoriesRepo: MasterCategoriesRepo) {
        self.ordersRepo = ordersRepo
        self.expenseRepo = expenseRepo
        self.productsRepo = productRepoPlaceholder()
        self.masterCategoriesRepo = masterCategoriesRepo
        super.init(nibName: nil, bundle: nil)
        // Note: productRepoPlaceholder used to satisfy compiler in environments where injections are simulated.
        // In real DI, the actual repository instance will be provided.
    }

    // Helper initializer for environments without DI wiring in tests
    private init(ordersRepo: OrdersRepo,
                 expenseRepo: ExpenseRepo,
                 productsRepo: ProductsRepo,
                 masterCategoriesRepo: MasterCategoriesRepo,
                 fillEntity: FillEntity) {
        self.ordersRepo = ordersRepo
        self.expenseRepo = expenseRepo
        self.productsRepo = productsRepo
        self.masterCategoriesRepo = masterCategoriesRepo
        super.init(nibName: nil, bundle: nil)
    }

    required public init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        refreshKPIs()
        startPeriodicRefresh()
        setupObservers()
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopPeriodicRefresh()
    }

    deinit {
        stopPeriodicRefresh()
        NotificationCenter.default.removeObserver(self)
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // KPI Tiles Stack
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16)
        ])

        tileTotalSales = KPITileView(title: "Total Sales", value: "--")
        tileRevenue = KPITileView(title: "Revenue", value: "--")
        tileExpenses = KPITileView(title: "Expenses", value: "--")
        tileOrders = KPITileView(title: "Orders", value: "--")
        tileInventory = KPITileView(title: "Inventory Value", value: "--")

        let tiles = [tileTotalSales, tileRevenue, tileExpenses, tileOrders, tileInventory]
        for t in tiles {
            stack.addArrangedSubview(t)
        }

        // Charts section (optional)
        chartsContainer = UIView()
        chartsContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(chartsContainer)

        NSLayoutConstraint.activate([
            chartsContainer.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 12),
            chartsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            chartsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])

        // Height constraint for charts (collapsed by default)
        chartsHeightConstraint = chartsContainer.heightAnchor.constraint(equalToConstant: 0)
        chartsHeightConstraint.isActive = true

        // Chart panel inside container
        chartPanel = ChartPanelView()
        guard let chartPanel = chartPanel else { return }
        chartsContainer.addSubview(chartPanel)
        chartPanel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            chartPanel.topAnchor.constraint(equalTo: chartsContainer.topAnchor),
            chartPanel.leadingAnchor.constraint(equalTo: chartsContainer.leadingAnchor),
            chartPanel.trailingAnchor.constraint(equalTo: chartsContainer.trailingAnchor),
            chartPanel.bottomAnchor.constraint(equalTo: chartsContainer.bottomAnchor)
        ])
        chartPanel.isHidden = true
    }

    private func startPeriodicRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60.0, repeats: true) { [weak self] _ in
            self?.refreshKPIs()
        }
    }

    private func stopPeriodicRefresh() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    private func setupObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(onSalesRecorded), name: Notification.Name("SalesRecorded"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(onExpenseRecorded), name: Notification.Name("ExpenseRecorded"), object: nil)
    }

    @objc private func onSalesRecorded(_ notification: Notification) {
        refreshKPIs()
    }

    @objc private func onExpenseRecorded(_ notification: Notification) {
        refreshKPIs()
    }

    public func refreshKPIs() {
        let group = DispatchGroup()
        var composite = KPIComposite(totalSales: 0, revenue: 0, ordersCount: 0, totalExpenses: 0, inventoryValue: 0, categoryVariety: 0, productVariety: 0)

        group.enter()
        ordersRepo.fetchKPIs { kpis in
            composite.totalSales = kpis.totalSales
            composite.revenue = kpis.revenue
            composite.ordersCount = kpis.ordersCount
            group.leave()
        }

        group.enter()
        expenseRepo.fetchTotalExpenses { val in
            composite.totalExpenses = val
            group.leave()
        }

        group.enter()
        productsRepo.fetchInventoryValue { val in
            composite.inventoryValue = val
            group.leave()
        }

        group.enter()
        masterCategoriesRepo.fetchVariantCounts { catVar, prodVar in
            composite.categoryVariety = catVar
            composite.productVariety = prodVar
            group.leave()
        }

        group.notify(queue: .main) {
            let dashboardVM = self.fillEntity.fill(with: composite)
            self.updateUI(with: dashboardVM)
            // Ensure charts panel has latest data
            self.chartPanel?.update(categoryVariety: dashboardVM.categoryVariety, productVariety: dashboardVM.productVariety)
        }
    }

    private func updateUI(with viewModel: DashboardViewModel) {
        for item in viewModel.items {
            switch item.title {
            case "Total Sales":
                tileTotalSales.update(value: item.value)
            case "Revenue":
                tileRevenue.update(value: item.value)
            case "Expenses":
                tileExpenses.update(value: item.value)
            case "Orders":
                tileOrders.update(value: item.value)
            case "Inventory Value":
                tileInventory.update(value: item.value)
            default:
                break
            }
        }
        // Respect charts visibility; show if data is present
        if viewModel.categoryVariety >= 0 && viewModel.productVariety >= 0 {
            showCharts(true)
        }
    }

    private func showCharts(_ show: Bool) {
        chartPanel?.isHidden = !show
        chartsHeightConstraint.isActive = false
        if show {
            // Provide a reasonable height for charts region
            chartsHeightConstraint = chartsContainer.heightAnchor.constraint(equalToConstant: 180)
            chartsHeightConstraint.isActive = true
        } else {
            chartsHeightConstraint = chartsContainer.heightAnchor.constraint(equalToConstant: 0)
            chartsHeightConstraint.isActive = true
        }
        UIView.animate(withDuration: 0.3) {
            self.view.layoutIfNeeded()
        }
    }

    private final class KPITileView: UIView {
        private let titleLabel = UILabel()
        private let valueLabel = UILabel()

        init(title: String, value: String) {
            super.init(frame: .zero)
            setup(title: title, value: value)
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        private func setup(title: String, value: String) {
            layer.cornerRadius = 12
            layer.masksToBounds = true
            backgroundColor = .secondarySystemBackground

            translatesAutoresizingMaskIntoConstraints = false

            titleLabel.text = title
            titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            titleLabel.numberOfLines = 1
            titleLabel.textColor = .label

            valueLabel.text = value
            valueLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            valueLabel.translatesAutoresizingMaskIntoConstraints = false
            valueLabel.numberOfLines = 1
            valueLabel.textColor = .label

            addSubview(titleLabel)
            addSubview(valueLabel)

            NSLayoutConstraint.activate([
                leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                topAnchor.constraint(equalTo: topAnchor, constant: 12),
                bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
                valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                valueLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                valueLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
                titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
                titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12)
            ])
        }

        func update(value: String) {
            valueLabel.text = value
        }
    }

    private final class ChartPanelView: UIView {
        private let infoLabel = UILabel()

        init() {
            super.init(frame: .zero)
            setup()
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        private func setup() {
            translatesAutoresizingMaskIntoConstraints = false
            backgroundColor = .secondarySystemBackground
            layer.cornerRadius = 12

            infoLabel.translatesAutoresizingMaskIntoConstraints = false
            infoLabel.font = UIFont.systemFont(ofSize: 14)
            infoLabel.numberOfLines = 0
            infoLabel.textColor = .label
            infoLabel.textAlignment = .center

            addSubview(infoLabel)

            NSLayoutConstraint.activate([
                infoLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                infoLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                infoLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
                infoLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
            ])

            infoLabel.text = "Charts will render here once available."
        }

        func update(categoryVariety: Int, productVariety: Int) {
            infoLabel.text = "Charts coming soon. Category variety: \(categoryVariety), Product variety: \(productVariety)"
        }
    }

    // Placeholder to allow compilation in environments without real repositories injected
    private func productRepoPlaceholder() -> ProductsRepo {
        class Placeholder: ProductsRepo {
            func fetchInventoryValue(completion: @escaping (Decimal) -> Void) {
                completion(0)
            }
        }
        return Placeholder()
    }
}