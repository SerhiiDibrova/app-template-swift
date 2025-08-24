package DashboardModule

import UIKit

// MARK: - Protocols

protocol ModuleBindable {
    func refreshKPIs()
}

protocol OrdersRepository {
    func fetchRevenueForCurrentPeriod() -> Double
    func fetchRevenueDeltaForCurrentPeriod() -> Double
    func fetchOrdersCountForCurrentPeriod() -> Int
    func fetchOrdersDeltaForCurrentPeriod() -> Double
}

protocol ExpensesRepository {
    func fetchExpensesForCurrentPeriod() -> Double
    func fetchExpensesDeltaForCurrentPeriod() -> Double
}

protocol ProductsRepository {
    func fetchProductsCountForCurrentPeriod() -> Int
    func fetchProductsDeltaForCurrentPeriod() -> Double
}

protocol MasterCategoriesRepository {
    func fetchCurrentPeriodCategoriesCount() -> Int
    func fetchCurrentPeriodCategoriesDelta() -> Double
}

protocol ThirdCategoriesRepository {
    func fetchCurrentPeriodCategoriesCount() -> Int
    func fetchCurrentPeriodCategoriesDelta() -> Double
}

protocol VendorsRepository {
    func fetchVendorsCountForCurrentPeriod() -> Int
    func fetchVendorsDeltaForCurrentPeriod() -> Double
}

// MARK: - Localization

final class Localizer {
    static let shared = Localizer()
    private var translations: [String: String] = [
        "dashboard.kpi.revenue": "Revenue",
        "dashboard.kpi.expenses": "Expenses",
        "dashboard.kpi.orders": "Orders",
        "dashboard.kpi.profit": "Profit",
        "dashboard.kpi.products": "Products",
        "dashboard.kpi.vendors": "Vendors",
        "charts.placeholder": "Charts placeholder"
    ]
    
    func localized(_ key: String) -> String {
        translations[key] ?? key
    }
    
    func setTranslations(_ t: [String: String]) {
        translations = t
    }
}

// MARK: - Data Models

struct CurrentPeriodAggregates {
    let revenue: Double
    let revenueDelta: Double
    let expenses: Double
    let expensesDelta: Double
    let orders: Int
    let ordersDelta: Double
    let products: Int
    let productsDelta: Double
    let vendors: Int
    let vendorsDelta: Double
    let categories: Int
    let categoriesDelta: Double
}

// MARK: - KPI Item

struct KPIItem {
    let id: String
    let title: String
    let value: String
    let delta: String?
    let color: UIColor
}

// MARK: - Mapper

final class FillEntityMapper {
    private let currencyFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.maximumFractionDigits = 2
        return f
    }()
    
    private func formatCurrency(_ amount: Double) -> String {
        currencyFormatter.string(from: NSNumber(value: amount)) ?? "\(amount)"
    }
    
    private func formatDelta(_ delta: Double) -> String? {
        guard delta != 0 else { return nil }
        let sign = delta > 0 ? "+" : "-"
        let absDelta = abs(delta)
        // Show as percentage if small, otherwise as currency delta
        // Here we use percentage for simplicity when delta is within -100 to 100
        if absDelta <= 100 {
            return "\(sign)\(absDelta)%"
        } else {
            return "\(sign)\(formatCurrency(absDelta))"
        }
    }
    
    func map(aggregates: CurrentPeriodAggregates) -> [KPIItem] {
        var items: [KPIItem] = []
        
        // Revenue
        items.append(KPIItem(
            id: "revenue",
            title: Localizer.shared.localized("dashboard.kpi.revenue"),
            value: formatCurrency(aggregates.revenue),
            delta: formatDelta(aggregates.revenueDelta),
            color: UIColor.systemBlue
        ))
        
        // Expenses
        items.append(KPIItem(
            id: "expenses",
            title: Localizer.shared.localized("dashboard.kpi.expenses"),
            value: formatCurrency(aggregates.expenses),
            delta: formatDelta(aggregates.expensesDelta),
            color: UIColor.systemRed
        ))
        
        // Orders
        items.append(KPIItem(
            id: "orders",
            title: Localizer.shared.localized("dashboard.kpi.orders"),
            value: "\(aggregates.orders)",
            delta: formatDelta(aggregates.ordersDelta),
            color: UIColor.systemGreen
        ))
        
        // Profit (Revenue - Expenses)
        let profit = aggregates.revenue - aggregates.expenses
        let profitDelta = aggregates.revenueDelta - aggregates.expensesDelta
        items.append(KPIItem(
            id: "profit",
            title: Localizer.shared.localized("dashboard.kpi.profit"),
            value: formatCurrency(profit),
            delta: formatDelta(profitDelta),
            color: UIColor.systemPurple
        ))
        
        // Products
        items.append(KPIItem(
            id: "products",
            title: Localizer.shared.localized("dashboard.kpi.products"),
            value: "\(aggregates.products)",
            delta: formatDelta(aggregates.productsDelta),
            color: UIColor.systemOrange
        ))
        
        // Vendors
        items.append(KPIItem(
            id: "vendors",
            title: Localizer.shared.localized("dashboard.kpi.vendors"),
            value: "\(aggregates.vendors)",
            delta: formatDelta(aggregates.vendorsDelta),
            color: UIColor.systemTeal
        ))
        
        return items
    }
}

// MARK: - KPI Cell

final class KPICollectionViewCell: UICollectionViewCell {
    static let identifier = "KPICollectionViewCell"
    
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let deltaLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    func configure(with item: KPIItem) {
        titleLabel.text = item.title
        valueLabel.text = item.value
        deltaLabel.text = item.delta
        contentView.backgroundColor = item.color.withAlphaComponent(0.12)
        contentView.layer.borderColor = item.color.withAlphaComponent(0.5).cgColor
        contentView.layer.borderWidth = 1.0
        contentView.layer.cornerRadius = 12.0
    }
    
    private func setupUI() {
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        valueLabel.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        valueLabel.textColor = .label
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        deltaLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        deltaLabel.textColor = .secondaryLabel
        deltaLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(valueLabel)
        contentView.addSubview(deltaLabel)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            deltaLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            deltaLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: deltaLabel.leadingAnchor, constant: -8),
            
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            valueLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            valueLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }
}

// MARK: - Dashboard Module Controller

final class DashboardModuleController: UIViewController, ModuleBindable {
    
    // Dependencies
    private let fillEntityMapper: FillEntityMapper
    private let ordersRepo: OrdersRepository
    private let expensesRepo: ExpensesRepository
    private let productsRepo: ProductsRepository
    private let masterCategoriesRepo: MasterCategoriesRepository
    private let thirdCategoriesRepo: ThirdCategoriesRepository
    private let vendorsRepo: VendorsRepository
    
    // UI
    private var collectionView: UICollectionView!
    private var chartsPlaceholderView: UIView!
    private var placeholderLabel: UILabel!
    private var kpiItems: [KPIItem] = []
    
    // Localization
    private var languageChangedObserver: NSObjectProtocol?
    private var masterDataChangedObserver: NSObjectProtocol?
    
    // Init
    init(
        fillEntityMapper: FillEntityMapper,
        ordersRepo: OrdersRepository,
        expensesRepo: ExpensesRepository,
        productsRepo: ProductsRepository,
        masterCategoriesRepo: MasterCategoriesRepository,
        thirdCategoriesRepo: ThirdCategoriesRepository,
        vendorsRepo: VendorsRepository
    ) {
        self.fillEntityMapper = fillEntityMapper
        self.ordersRepo = ordersRepo
        self.expensesRepo = expensesRepo
        self.productsRepo = productsRepo
        self.masterCategoriesRepo = masterCategoriesRepo
        self.thirdCategoriesRepo = thirdCategoriesRepo
        self.vendorsRepo = vendorsRepo
        super.init(nibName: nil, bundle: nil)
        setupLanguageObserver()
        setupMasterDataObserver()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        if let observer = languageChangedObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = masterDataChangedObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        refreshKPIs()
    }
    
    // MARK: - ModuleBindable
    
    func refreshKPIs() {
        refreshKPIsCore()
    }
    
    // MARK: - Internal Helpers
    
    private func refreshKPIsCore() {
        // Fetch current period aggregates from repositories
        let revenue = ordersRepo.fetchRevenueForCurrentPeriod()
        let revenueDelta = ordersRepo.fetchRevenueDeltaForCurrentPeriod()
        let expenses = expensesRepo.fetchExpensesForCurrentPeriod()
        let expensesDelta = expensesRepo.fetchExpensesDeltaForCurrentPeriod()
        let orders = ordersRepo.fetchOrdersCountForCurrentPeriod()
        let ordersDelta = ordersRepo.fetchOrdersDeltaForCurrentPeriod()
        let products = productsRepo.fetchProductsCountForCurrentPeriod()
        let productsDelta = productsRepo.fetchProductsDeltaForCurrentPeriod()
        let vendors = vendorsRepo.fetchVendorsCountForCurrentPeriod()
        let vendorsDelta = vendorsRepo.fetchVendorsDeltaForCurrentPeriod()
        let categories = masterCategoriesRepo.fetchCurrentPeriodCategoriesCount() + thirdCategoriesRepo.fetchCurrentPeriodCategoriesCount()
        let categoriesDelta = masterCategoriesRepo.fetchCurrentPeriodCategoriesDelta() + thirdCategoriesRepo.fetchCurrentPeriodCategoriesDelta()
        
        let aggregates = CurrentPeriodAggregates(
            revenue: revenue,
            revenueDelta: revenueDelta,
            expenses: expenses,
            expensesDelta: expensesDelta,
            orders: orders,
            ordersDelta: ordersDelta,
            products: products,
            productsDelta: productsDelta,
            vendors: vendors,
            vendorsDelta: vendorsDelta,
            categories: categories,
            categoriesDelta: categoriesDelta
        )
        
        let items = fillEntityMapper.map(aggregates: aggregates)
        self.kpiItems = items
        self.collectionView.reloadData()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // Collection View Layout
        let layout = UICollectionViewFlowLayout()
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        let width = view.bounds.width
        let itemWidth = (width - 36) / 2 // two columns
        layout.itemSize = CGSize(width: max(140, itemWidth), height: 100)
        
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .systemBackground
        collectionView.register(KPICollectionViewCell.self, forCellWithReuseIdentifier: KPICollectionViewCell.identifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        view.addSubview(collectionView)
        
        // Charts placeholder (compact area)
        chartsPlaceholderView = UIView()
        chartsPlaceholderView.translatesAutoresizingMaskIntoConstraints = false
        chartsPlaceholderView.backgroundColor = UIColor.systemGray6
        chartsPlaceholderView.layer.cornerRadius = 12.0
        view.addSubview(chartsPlaceholderView)
        
        placeholderLabel = UILabel()
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.text = Localizer.shared.localized("charts.placeholder")
        placeholderLabel.textColor = .secondaryLabel
        chartsPlaceholderView.addSubview(placeholderLabel)
        
        // Constraints
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            collectionView.heightAnchor.constraint(equalToConstant: 240),
            
            chartsPlaceholderView.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: 12),
            chartsPlaceholderView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            chartsPlaceholderView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            chartsPlaceholderView.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            chartsPlaceholderView.heightAnchor.constraint(equalToConstant: 180),
            
            placeholderLabel.centerXAnchor.constraint(equalTo: chartsPlaceholderView.centerXAnchor),
            placeholderLabel.centerYAnchor.constraint(equalTo: chartsPlaceholderView.centerYAnchor)
        ])
    }
    
    // MARK: - Language & Data Change Handling
    
    private func setupLanguageObserver() {
        languageChangedObserver = NotificationCenter.default.addObserver(forName: .languageChanged, object: nil, queue: .main) { [weak self] _ in
            self?.refreshKPIs()
        }
    }
    
    private func setupMasterDataObserver() {
        masterDataChangedObserver = NotificationCenter.default.addObserver(forName: .masterDataChanged, object: nil, queue: .main) { [weak self] _ in
            self?.refreshKPIs()
        }
    }
}

// MARK: - Data Source & Delegate

extension DashboardModuleController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return kpiItems.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell { 
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: KPICollectionViewCell.identifier, for: indexPath) as? KPICollectionViewCell else {
            return UICollectionViewCell()
        }
        let item = kpiItems[indexPath.item]
        cell.configure(with: item)
        return cell
    }
}

// MARK: - Notification Name

extension Notification.Name {
    static let languageChanged = Notification.Name("LanguageChanged")
    static let masterDataChanged = Notification.Name("MasterDataChanged")
}