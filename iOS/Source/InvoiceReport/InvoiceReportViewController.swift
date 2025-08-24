// package com.company.invoice
import UIKit

// MARK: - Models

struct Invoice {
    let id: String
    let number: String
    let date: Date
    let status: String
    let amount: Double
}

struct InvoiceDetail {
    let id: String
    let items: [InvoiceLineItem]
}

struct InvoiceLineItem {
    let description: String
    let quantity: Int
    let price: Double
}

struct KPIModel {
    let totalInvoices: Int
    let totalAmount: Double
    let averageInvoice: Double
}

struct InvoiceFilters {
    var fromDate: Date
    var toDate: Date
    var status: String
    var searchText: String
}

// MARK: - Protocols

protocol OrdersRepo {
    func fetchInvoices(filters: InvoiceFilters, completion: @escaping (Result<[Invoice], Error>) -> Void)
    func fetchInvoiceDetail(for id: String, completion: @escaping (Result<InvoiceDetail, Error>) -> Void)
}

// MARK: - Mock Repository (for demonstration)

class MockOrdersRepo: OrdersRepo {
    private func sampleInvoices() -> [Invoice] {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return [
            Invoice(id: "INV-1001", number: "INV-1001", date: formatter.date(from: "2025/08/01")!, status: "Open", amount: 1200.0),
            Invoice(id: "INV-1002", number: "INV-1002", date: formatter.date(from: "2025/08/05")!, status: "Paid", amount: 850.0),
            Invoice(id: "INV-1003", number: "INV-1003", date: formatter.date(from: "2025/08/10")!, status: "Open", amount: 430.0),
            Invoice(id: "INV-1004", number: "INV-1004", date: formatter.date(from: "2025/07/22")!, status: "Cancelled", amount: 0.0),
            Invoice(id: "INV-1005", number: "INV-1005", date: formatter.date(from: "2025/08/15")!, status: "Paid", amount: 2100.0)
        ]
    }
    
    private func sampleDetail(for id: String) -> InvoiceDetail {
        let items = [
            InvoiceLineItem(description: "Consulting Services", quantity: 2, price: 350),
            InvoiceLineItem(description: "Implementation", quantity: 1, price: 500),
            InvoiceLineItem(description: "Support", quantity: 5, price: 80)
        ]
        return InvoiceDetail(id: id, items: items)
    }
    
    func fetchInvoices(filters: InvoiceFilters, completion: @escaping (Result<[Invoice], Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.4) {
            var inv = self.sampleInvoices()
            // Filter by date
            inv = inv.filter { invoice in
                invoice.date >= filters.fromDate && invoice.date <= filters.toDate
            }
            // Filter by status (All means no filter)
            if filters.status != "All" {
                inv = inv.filter { $0.status == filters.status }
            }
            // Filter by search text in number
            if !filters.searchText.isEmpty {
                inv = inv.filter { $0.number.contains(filters.searchText) }
            }
            completion(.success(inv))
        }
    }
    
    func fetchInvoiceDetail(for id: String, completion: @escaping (Result<InvoiceDetail, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.25) {
            let detail = self.sampleDetail(for: id)
            completion(.success(detail))
        }
    }
}

// MARK: - Export/Print Services

class ExportService {
    static let shared = ExportService()
    
    func export(report: String, from viewController: UIViewController) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("InvoiceReport.txt")
        do {
            try report.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            // If write fails, present a simple alert
            let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""),
                                        message: NSLocalizedString("Unable to prepare export.", comment: ""),
                                        preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
            viewController.present(alert, animated: true, completion: nil)
            return
        }
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        viewController.present(activityVC, animated: true, completion: nil)
    }
}

class PrintService {
    static let shared = PrintService()
    
    func print(report: String, from viewController: UIViewController) {
        // For simplicity, reuse export flow for printing via activity view controller
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("InvoiceReport_Print.txt")
        do {
            try report.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""),
                                        message: NSLocalizedString("Unable to prepare print.", comment: ""),
                                        preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
            viewController.present(alert, animated: true, completion: nil)
            return
        }
        let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        viewController.present(activityVC, animated: true, completion: nil)
    }
}

// MARK: - ViewModel

class InvoiceReportViewModel {
    private let repo: OrdersRepo
    private var currentFilters: InvoiceFilters
    
    // Data
    private(set) var invoices: [Invoice] = [] {
        didSet { onInvoicesChanged?() }
    }
    private(set) var kpi: KPIModel? {
        didSet { onKPIChanged?() }
    }
    private(set) var selectedInvoiceDetail: InvoiceDetail? {
        didSet { onSelectedInvoiceDetailChanged?() }
    }
    private(set) var isLoading: Bool = false {
        didSet { onLoadingStateChanged?() }
    }
    private(set) var errorMessage: String? {
        didSet { onErrorChanged?() }
    }
    
    // Bindings
    var onInvoicesChanged: (() -> Void)?
    var onKPIChanged: (() -> Void)?
    var onSelectedInvoiceDetailChanged: (() -> Void)?
    var onLoadingStateChanged: (() -> Void)?
    var onErrorChanged: (() -> Void)?
    
    init(repo: OrdersRepo) {
        self.repo = repo
        // Default filter setup
        let today = Date()
        let from = Calendar.current.date(byAdding: .day, value: -14, to: today) ?? today
        self.currentFilters = InvoiceFilters(fromDate: from, toDate: today, status: "All", searchText: "")
    }
    
    func loadInvoices() {
        isLoading = true
        repo.fetchInvoices(filters: currentFilters) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let invoices):
                self.invoices = invoices
                self.updateKPI(with: invoices)
            case .failure(let error):
                self.errorMessage = error.localizedDescription
            }
        }
    }
    
    func applyFilters(_ filters: InvoiceFilters) {
        self.currentFilters = filters
        loadInvoices()
    }
    
    func refresh() {
        loadInvoices()
    }
    
    func loadInvoiceDetail(for id: String) {
        repo.fetchInvoiceDetail(for: id) { [weak self] result in
            switch result {
            case .success(let detail):
                self?.selectedInvoiceDetail = detail
            case .failure:
                self?.selectedInvoiceDetail = nil
            }
        }
    }
    
    private func updateKPI(with invoices: [Invoice]) {
        let totalInvoices = invoices.count
        let totalAmount = invoices.reduce(0.0) { $0 + $1.amount }
        let avg = totalInvoices > 0 ? totalAmount / Double(totalInvoices) : 0.0
        self.kpi = KPIModel(totalInvoices: totalInvoices, totalAmount: totalAmount, averageInvoice: avg)
    }
}

// MARK: - Detail View Controller

class InvoiceDetailViewController: UIViewController {
    private let detailLabel = UILabel()
    private var detail: InvoiceDetail?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        detailLabel.numberOfLines = 0
        detailLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(detailLabel)
        NSLayoutConstraint.activate([
            detailLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 16),
            detailLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            detailLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
        updateUI()
    }
    
    func update(with detail: InvoiceDetail?) {
        self.detail = detail
        updateUI()
    }
    
    private func updateUI() {
        if let d = detail {
            var lines: [String] = []
            lines.append("Invoice ID: \(d.id)")
            lines.append("Items:")
            for it in d.items {
                lines.append("- \(it.description): \(it.quantity) x \(String(format: "%.2f", it.price))")
            }
            detailLabel.text = lines.joined(separator: "\n")
        } else {
            detailLabel.text = NSLocalizedString("Select an invoice to view details.", comment: "")
        }
    }
}

// MARK: - Invoice Report View Controller

class InvoiceReportViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    // Dependencies
    private let viewModel: InvoiceReportViewModel
    private let repository: OrdersRepo
    
    // UI Components
    private let headerView = UIView()
    private let titleLabel = UILabel()
    private let exportButton = UIButton(type: .system)
    private let printButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    
    private let filterBarView = UIView()
    private let fromDatePicker = UIDatePicker()
    private let toDatePicker = UIDatePicker()
    private let statusSegment = UISegmentedControl(items: ["All", "Open", "Paid", "Cancelled"])
    private let searchTextField = UITextField()
    private let applyButton = UIButton(type: .system)
    
    private let kpiView = UIView()
    private let kpiTotalInvoicesLabel = UILabel()
    private let kpiTotalInvoicesValueLabel = UILabel()
    private let kpiTotalAmountLabel = UILabel()
    private let kpiTotalAmountValueLabel = UILabel()
    private let kpiAverageLabel = UILabel()
    private let kpiAverageValueLabel = UILabel()
    
    private let masterContainer = UIView()
    private let tableView = UITableView()
    
    private let detailContainer = UIView()
    private let detailVC = InvoiceDetailViewController()
    
    private var rootStackView: UIStackView = UIStackView()
    private var loadingOverlay = UIView()
    private var activityIndicator = UIActivityIndicatorView(style: .large)
    
    // Data
    private var visibleInvoices: [Invoice] { viewModel.invoices }
    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        return df
    }()
    
    // Initialization
    init(repo: OrdersRepo) {
        self.repository = repo
        self.viewModel = InvoiceReportViewModel(repo: repo)
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("Invoice Report", comment: "")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        setupUI()
        setupBindings()
        loadPersistedFiltersOrDefaults()
    }
    
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        adjustLayoutForSizeClass()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // Header
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)
        setupHeader()
        
        // Filter Bar
        filterBarView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterBarView)
        setupFilterBar()
        
        // KPI View
        kpiView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(kpiView)
        setupKPIView()
        
        // Master (Invoices List)
        masterContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(masterContainer)
        setupMasterList()
        
        // Detail
        detailContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(detailContainer)
        setupDetailPane()
        
        // Layout root
        rootStackView = UIStackView(arrangedSubviews: [masterContainer, detailContainer])
        rootStackView.axis = .horizontal
        rootStackView.alignment = .fill
        rootStackView.distribution = .fillEqually
        rootStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rootStackView)
        NSLayoutConstraint.activate([
            rootStackView.topAnchor.constraint(equalTo: kpiView.bottomAnchor, constant: 8),
            rootStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            rootStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            rootStackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // Loading overlay
        loadingOverlay.translatesAutoresizingMaskIntoConstraints = false
        loadingOverlay.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        loadingOverlay.isHidden = true
        view.addSubview(loadingOverlay)
        NSLayoutConstraint.activate([
            loadingOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            loadingOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            loadingOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingOverlay.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: loadingOverlay.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: loadingOverlay.centerYAnchor)
        ])
        
        // Accessibility
        headerView.isAccessibilityElement = true
        filterBarView.isAccessibilityElement = true
        tableView.isAccessibilityElement = true
        detailContainer.isAccessibilityElement = true
    }
    
    private func setupHeader() {
        // Title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.text = NSLocalizedString("Invoice Report", comment: "")
        headerView.addSubview(titleLabel)
        
        // Actions
        exportButton.translatesAutoresizingMaskIntoConstraints = false
        exportButton.setTitle(NSLocalizedString("Export", comment: ""), for: .normal)
        exportButton.addTarget(self, action: #selector(exportTapped), for: .touchUpInside)
        headerView.addSubview(exportButton)
        
        printButton.translatesAutoresizingMaskIntoConstraints = false
        printButton.setTitle(NSLocalizedString("Print", comment: ""), for: .normal)
        printButton.addTarget(self, action: #selector(printTapped), for: .touchUpInside)
        headerView.addSubview(printButton)
        
        refreshButton.translatesAutoresizingMaskIntoConstraints = false
        refreshButton.setTitle(NSLocalizedString("Refresh", comment: ""), for: .normal)
        refreshButton.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)
        headerView.addSubview(refreshButton)
        
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.setTitle(NSLocalizedString("Close", comment: ""), for: .normal)
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        headerView.addSubview(closeButton)
        
        // Layout
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 44),
            
            titleLabel.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 12),
            
            closeButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            closeButton.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -12),
            
            refreshButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            refreshButton.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),
            
            printButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            printButton.trailingAnchor.constraint(equalTo: refreshButton.leadingAnchor, constant: -8),
            
            exportButton.centerYAnchor.constraint(equalTo: headerView.centerYAnchor),
            exportButton.trailingAnchor.constraint(equalTo: printButton.leadingAnchor, constant: -8)
        ])
        
        // Accessibility labels
        exportButton.accessibilityLabel = NSLocalizedString("Export invoices", comment: "")
        printButton.accessibilityLabel = NSLocalizedString("Print invoices", comment: "")
        refreshButton.accessibilityLabel = NSLocalizedString("Refresh invoices", comment: "")
        closeButton.accessibilityLabel = NSLocalizedString("Close view", comment: "")
    }
    
    private func setupFilterBar() {
        // From/To dates
        fromDatePicker.translatesAutoresizingMaskIntoConstraints = false
        fromDatePicker.datePickerMode = .date
        toDatePicker.translatesAutoresizingMaskIntoConstraints = false
        toDatePicker.datePickerMode = .date
        fromDatePicker.preferredDatePickerStyle = .wheels
        toDatePicker.preferredDatePickerStyle = .wheels
        
        // Status
        statusSegment.selectedSegmentIndex = 0
        statusSegment.translatesAutoresizingMaskIntoConstraints = false
        
        // Search
        searchTextField.translatesAutoresizingMaskIntoConstraints = false
        searchTextField.placeholder = NSLocalizedString("Search by invoice #", comment: "")
        searchTextField.borderStyle = .roundedRect
        
        // Apply Button
        applyButton.translatesAutoresizingMaskIntoConstraints = false
        applyButton.setTitle(NSLocalizedString("Apply", comment: ""), for: .normal)
        applyButton.addTarget(self, action: #selector(applyFiltersTapped), for: .touchUpInside)
        
        // Add to filterBar
        filterBarView.addSubview(fromDatePicker)
        filterBarView.addSubview(toDatePicker)
        filterBarView.addSubview(statusSegment)
        filterBarView.addSubview(searchTextField)
        filterBarView.addSubview(applyButton)
        
        // Layout
        let margins = filterBarView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            filterBarView.topAnchor.constraint(equalTo: headerView.bottomAnchor, constant: 8),
            filterBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            filterBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            filterBarView.heightAnchor.constraint(equalToConstant: 110),
            
            fromDatePicker.topAnchor.constraint(equalTo: filterBarView.topAnchor),
            fromDatePicker.leadingAnchor.constraint(equalTo: filterBarView.leadingAnchor),
            fromDatePicker.widthAnchor.constraint(equalToConstant: 180),
            fromDatePicker.heightAnchor.constraint(equalToConstant: 80),
            
            toDatePicker.topAnchor.constraint(equalTo: filterBarView.topAnchor),
            toDatePicker.leadingAnchor.constraint(equalTo: fromDatePicker.trailingAnchor, constant: 8),
            toDatePicker.widthAnchor.constraint(equalToConstant: 180),
            toDatePicker.heightAnchor.constraint(equalToConstant: 80),
            
            statusSegment.topAnchor.constraint(equalTo: fromDatePicker.bottomAnchor, constant: 8),
            statusSegment.leadingAnchor.constraint(equalTo: filterBarView.leadingAnchor),
            statusSegment.trailingAnchor.constraint(equalTo: filterBarView.trailingAnchor),
            statusSegment.heightAnchor.constraint(equalToConstant: 30),
            
            searchTextField.topAnchor.constraint(equalTo: statusSegment.bottomAnchor, constant: 8),
            searchTextField.leadingAnchor.constraint(equalTo: filterBarView.leadingAnchor),
            searchTextField.trailingAnchor.constraint(equalTo: filterBarView.trailingAnchor),
            searchTextField.heightAnchor.constraint(equalToConstant: 34),
            
            applyButton.topAnchor.constraint(equalTo: searchTextField.bottomAnchor, constant: 6),
            applyButton.trailingAnchor.constraint(equalTo: filterBarView.trailingAnchor)
        ])
        
        // Accessibility
        fromDatePicker.accessibilityLabel = NSLocalizedString("From date", comment: "")
        toDatePicker.accessibilityLabel = NSLocalizedString("To date", comment: "")
        statusSegment.accessibilityLabel = NSLocalizedString("Status filter", comment: "")
        searchTextField.accessibilityLabel = NSLocalizedString("Search invoices", comment: "")
        applyButton.accessibilityLabel = NSLocalizedString("Apply filters", comment: "")
    }
    
    private func setupKPIView() {
        kpiView.backgroundColor = UIColor.secondarySystemBackground
        kpiView.layer.cornerRadius = 8
        kpiView.translatesAutoresizingMaskIntoConstraints = false
        // KPI blocks
        let totalInvoicesBlock = createKPIBlock(title: NSLocalizedString("Total Invoices", comment: ""),
                                                valueLabel: kpiTotalInvoicesValueLabel,
                                                descriptionLabel: kpiTotalInvoicesLabel)
        let totalAmountBlock = createKPIBlock(title: NSLocalizedString("Total Amount", comment: ""),
                                              valueLabel: kpiTotalAmountValueLabel,
                                              descriptionLabel: kpiTotalAmountLabel)
        let averageBlock = createKPIBlock(title: NSLocalizedString("Average Invoice", comment: ""),
                                          valueLabel: kpiAverageValueLabel,
                                          descriptionLabel: kpiAverageLabel)
        
        let stack = UIStackView(arrangedSubviews: [totalInvoicesBlock, totalAmountBlock, averageBlock])
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false
        kpiView.addSubview(stack)
        NSLayoutConstraint.activate([
            kpiView.topAnchor.constraint(equalTo: filterBarView.bottomAnchor, constant: 8),
            kpiView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            kpiView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            kpiView.heightAnchor.constraint(equalToConstant: 100),
            
            stack.topAnchor.constraint(equalTo: kpiView.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: kpiView.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: kpiView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: kpiView.trailingAnchor, constant: -8)
        ])
    }
    
    private func createKPIBlock(title: String, valueLabel: UILabel, descriptionLabel: UILabel) -> UIView {
        let block = UIView()
        block.translatesAutoresizingMaskIntoConstraints = false
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.font = UIFont.boldSystemFont(ofSize: 18)
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = UIFont.systemFont(ofSize: 12)
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        block.addSubview(titleLabel)
        block.addSubview(valueLabel)
        block.addSubview(descriptionLabel)
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: block.topAnchor, constant: 6),
            titleLabel.centerXAnchor.constraint(equalTo: block.centerXAnchor),
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            valueLabel.centerXAnchor.constraint(equalTo: block.centerXAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 4),
            descriptionLabel.centerXAnchor.constraint(equalTo: block.centerXAnchor)
        ])
        return block
    }
    
    private func setupMasterList() {
        masterContainer.translatesAutoresizingMaskIntoConstraints = false
        masterContainer.backgroundColor = UIColor.systemBackground
        tableView.translatesAutoresizingMaskIntoConstraints = false
        // Use subtitle style cell
        tableView.dataSource = self
        tableView.delegate = self
        masterContainer.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: masterContainer.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: masterContainer.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: masterContainer.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: masterContainer.trailingAnchor)
        ])
        // Do not register default cell to allow dynamic style; we handle creation manually
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 44
    }
    
    private func setupDetailPane() {
        detailContainer.backgroundColor = UIColor.systemBackground
        // Add child detail view controller
        addChild(detailVC)
        detailVC.view.translatesAutoresizingMaskIntoConstraints = false
        detailContainer.addSubview(detailVC.view)
        NSLayoutConstraint.activate([
            detailVC.view.topAnchor.constraint(equalTo: detailContainer.topAnchor),
            detailVC.view.bottomAnchor.constraint(equalTo: detailContainer.bottomAnchor),
            detailVC.view.leadingAnchor.constraint(equalTo: detailContainer.leadingAnchor),
            detailVC.view.trailingAnchor.constraint(equalTo: detailContainer.trailingAnchor)
        ])
        detailVC.didMove(toParent: self)
    }
    
    private func loadPersistedFiltersOrDefaults() {
        // Attempt to load saved filters
        let defaults = UserDefaults.standard
        if let fromTime = defaults.object(forKey: "InvoiceFiltersFrom") as? TimeInterval,
           let toTime = defaults.object(forKey: "InvoiceFiltersTo") as? TimeInterval,
           let status = defaults.string(forKey: "InvoiceFiltersStatus"),
           let search = defaults.string(forKey: "InvoiceFiltersSearch") {
            let fromDate = Date(timeIntervalSince1970: fromTime)
            let toDate = Date(timeIntervalSince1970: toTime)
            let filters = InvoiceFilters(fromDate: fromDate, toDate: toDate, status: status, searchText: search)
            applyFilters(filters)
        } else {
            // No persisted filters; load with defaults
            viewModel.loadInvoices()
        }
    }
    
    private func applyFilters(_ filters: InvoiceFilters) {
        viewModel.applyFilters(filters)
        // Persist
        let defaults = UserDefaults.standard
        defaults.set(filters.fromDate.timeIntervalSince1970, forKey: "InvoiceFiltersFrom")
        defaults.set(filters.toDate.timeIntervalSince1970, forKey: "InvoiceFiltersTo")
        defaults.set(filters.status, forKey: "InvoiceFiltersStatus")
        defaults.set(filters.searchText, forKey: "InvoiceFiltersSearch")
    }
    
    // MARK: - Bindings
    
    private func setupBindings() {
        // Invoices updated
        viewModel.onInvoicesChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.tableView.reloadData()
                self?.autoSelectFirstRowIfNeeded()
            }
        }
        // KPI
        viewModel.onKPIChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.updateKPIUI()
            }
        }
        // Detail
        viewModel.onSelectedInvoiceDetailChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.detailVC.update(with: self?.viewModel.selectedInvoiceDetail)
            }
        }
        // Loading
        viewModel.onLoadingStateChanged = { [weak self] in
            DispatchQueue.main.async {
                self?.setLoading(self?.viewModel.isLoading ?? false)
            }
        }
        // Error
        viewModel.onErrorChanged = { [weak self] in
            DispatchQueue.main.async {
                if let message = self?.viewModel.errorMessage {
                    self?.presentError(message)
                }
            }
        }
    }
    
    // MARK: - UI Helpers
    
    private func updateKPIUI() {
        if let k = viewModel.kpi {
            kpiTotalInvoicesValueLabel.text = "\(k.totalInvoices)"
            kpiTotalInvoicesLabel.text = NSLocalizedString("Total Invoices", comment: "")
            
            kpiTotalAmountValueLabel.text = "$" + String(format: "%.2f", k.totalAmount)
            kpiTotalAmountLabel.text = NSLocalizedString("Total Amount", comment: "")
            
            kpiAverageValueLabel.text = "$" + String(format: "%.2f", k.averageInvoice)
            kpiAverageLabel.text = NSLocalizedString("Average Invoice", comment: "")
        } else {
            kpiTotalInvoicesValueLabel.text = "-"
            kpiTotalInvoicesLabel.text = NSLocalizedString("Total Invoices", comment: "")
            kpiTotalAmountValueLabel.text = "-"
            kpiTotalAmountLabel.text = NSLocalizedString("Total Amount", comment: "")
            kpiAverageValueLabel.text = "-"
            kpiAverageLabel.text = NSLocalizedString("Average Invoice", comment: "")
        }
    }
    
    private func setLoading(_ loading: Bool) {
        loadingOverlay.isHidden = !loading
        if loading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }
    
    private func presentError(_ message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""),
                                      message: message,
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("Retry", comment: ""), style: .default, handler: { [weak self] _ in
            self?.viewModel.refresh()
        }))
        alert.addAction(UIAlertAction(title: NSLocalizedString("Close", comment: ""), style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    private func autoSelectFirstRowIfNeeded() {
        guard visibleInvoices.count > 0 else {
            detailVC.update(with: nil)
            return
        }
        // If there is no detail loaded yet, select first and load
        if viewModel.selectedInvoiceDetail == nil {
            let indexPath = IndexPath(row: 0, section: 0)
            tableView.selectRow(at: indexPath, animated: true, scrollPosition: .none)
            let id = visibleInvoices[0].id
            viewModel.loadInvoiceDetail(for: id)
        }
    }
    
    private func adjustLayoutForSizeClass() {
        let isCompact = traitCollection.horizontalSizeClass == .compact
        if isCompact {
            // In compact, show master list; hide or push detail when needed
            detailContainer.isHidden = true
        } else {
            detailContainer.isHidden = false
        }
    }
    
    // MARK: - Actions
    
    @objc private func exportTapped() {
        var summary = exportSummaryText()
        summary = "Invoice Report KPI:\n" +
                  (viewModel.kpi != nil ? "Total Invoices: \(viewModel.kpi!.totalInvoices)\nTotal Amount: $" + String(format: "%.2f", viewModel.kpi!.totalAmount) + "\nAverage Invoice: $" + String(format: "%.2f", viewModel.kpi!.averageInvoice) : "KPI N/A") + "\n\n" + summary
        ExportService.shared.export(report: summary, from: self)
    }
    
    @objc private func printTapped() {
        var summary = exportSummaryText()
        summary = "Invoice Report KPI:\n" +
                  (viewModel.kpi != nil ? "Total Invoices: \(viewModel.kpi!.totalInvoices)\nTotal Amount: $" + String(format: "%.2f", viewModel.kpi!.totalAmount) + "\nAverage Invoice: $" + String(format: "%.2f", viewModel.kpi!.averageInvoice) : "KPI N/A") + "\n\n" + summary
        PrintService.shared.print(report: summary, from: self)
    }
    
    @objc private func refreshTapped() {
        viewModel.refresh()
    }
    
    @objc private func closeTapped() {
        if let nav = navigationController {
            nav.popViewController(animated: true)
        } else {
            dismiss(animated: true, completion: nil)
        }
    }
    
    @objc private func applyFiltersTapped() {
        // Build filters from UI
        let fromDate = fromDatePicker.date
        let toDate = toDatePicker.date
        let statusIndex = statusSegment.selectedSegmentIndex
        let status = statusIndex >= 0 ? statusSegment.titleForSegment(at: statusIndex) ?? "All" : "All"
        let search = searchTextField.text ?? ""
        let filters = InvoiceFilters(fromDate: fromDate, toDate: toDate, status: status, searchText: search)
        applyFilters(filters)
    }
    
    private func exportSummaryText() -> String {
        var lines: [String] = []
        if let k = viewModel.kpi {
            lines.append("Invoice Report KPI:")
            lines.append("Total Invoices: \(k.totalInvoices)")
            lines.append("Total Amount: $" + String(format: "%.2f", k.totalAmount))
            lines.append("Average Invoice: $" + String(format: "%.2f", k.averageInvoice))
        } else {
            lines.append("Invoice Report KPI: N/A")
        }
        lines.append("Invoices:")
        for inv in visibleInvoices {
            lines.append("- \(inv.number) | \(inv.status) | \(dateFormatter.string(from: inv.date)) | $\(String(format: "%.2f", inv.amount))")
        }
        return lines.joined(separator: "\n")
    }
    
    // MARK: - UITableViewDataSource & Delegate
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return visibleInvoices.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let inv = visibleInvoices[indexPath.row]
        // Use subtitle style cell
        let cellIdentifier = "InvoiceCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: cellIdentifier) ?? UITableViewCell(style: .subtitle, reuseIdentifier: cellIdentifier)
        let dateStr = dateFormatter.string(from: inv.date)
        cell.textLabel?.text = "\(inv.number) - \(inv.status)"
        cell.detailTextLabel?.text = "\(dateStr)  •  $\(String(format: "%.2f", inv.amount))"
        cell.accessibilityLabel = "Invoice \(inv.number), \(inv.status), \(dateStr), amount \(inv.amount)"
        cell.selectionStyle = .blue
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let inv = visibleInvoices[indexPath.row]
        viewModel.loadInvoiceDetail(for: inv.id)
        // If compact, show detail on push
        if traitCollection.horizontalSizeClass == .compact {
            let detail = detailVC
            detail.update(with: viewModel.selectedInvoiceDetail)
            let detailNav = UINavigationController(rootViewController: detail)
            present(detailNav, animated: true, completion: nil)
        } else {
            // In split view, detail is visible
            // Ensure detail is updated via binding
        }
    }
}