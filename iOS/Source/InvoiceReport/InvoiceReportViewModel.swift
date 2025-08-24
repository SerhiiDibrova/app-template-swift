package InvoiceReport

import Foundation

public struct InvoiceFilterState {
    var dateFrom: Date?
    var dateTo: Date?
    var status: String?
    var searchText: String?
}

public final class InvoiceReportViewModel {
    
    private let repo: OrdersRepo
    private let mapper: FillEntityMapper
    private let exportService: ExportService
    private let printService: PrintService
    private let defaults: UserDefaults
    
    private var filterState: InvoiceFilterState
    public var shouldPersistFilters: Bool
    
    public private(set) var invoices: [InvoiceDto] = [] {
        didSet {
            DispatchQueue.main.async {
                self.onInvoicesUpdated?()
                self.computeAndPublishKPI()
            }
        }
    }
    
    public private(set) var kpiData: InvoiceKPIData?
    
    public var onInvoicesUpdated: (() -> Void)?
    public var onInvoiceDetailsUpdated: ((InvoiceDetailDto?) -> Void)?
    public var onKPIUpdated: (() -> Void)?
    public var onError: ((String) -> Void)?
    public var onLoadingStateChanged: ((Bool) -> Void)?
    public var onExportCompleted: (() -> Void)?
    public var onPrintCompleted: (() -> Void)?
    
    private var currentError: Error?
    
    public init(repo: OrdersRepo,
                mapper: FillEntityMapper,
                exportService: ExportService,
                printService: PrintService,
                defaults: UserDefaults = .standard,
                shouldPersistFilters: Bool = true) {
        self.repo = repo
        self.mapper = mapper
        self.exportService = exportService
        self.printService = printService
        self.defaults = defaults
        self.filterState = InvoiceFilterState(dateFrom: nil, dateTo: nil, status: nil, searchText: nil)
        self.shouldPersistFilters = shouldPersistFilters
        loadSavedFilters()
        loadInvoices()
    }
    
    private func loadSavedFilters() {
        guard shouldPersistFilters else { return }
        if let data = defaults.dictionary(forKey: "InvoiceReportFilters") {
            var newState = InvoiceFilterState(dateFrom: nil, dateTo: nil, status: nil, searchText: nil)
            if let from = data["dateFrom"] as? TimeInterval {
                newState.dateFrom = Date(timeIntervalSince1970: from)
            }
            if let to = data["dateTo"] as? TimeInterval {
                newState.dateTo = Date(timeIntervalSince1970: to)
            }
            if let st = data["status"] as? String {
                newState.status = st
            }
            if let stx = data["searchText"] as? String {
                newState.searchText = stx
            }
            self.filterState = newState
        }
    }
    
    private func saveFilters() {
        guard shouldPersistFilters else { return }
        var dict: [String: Any] = [
            "dateFrom": filterState.dateFrom?.timeIntervalSince1970 as Any,
            "dateTo": filterState.dateTo?.timeIntervalSince1970 as Any,
            "status": filterState.status as Any,
            "searchText": filterState.searchText as Any
        ]
        defaults.set(dict, forKey: "InvoiceReportFilters")
    }
    
    public func applyFilters(_ state: InvoiceFilterState) {
        self.filterState = state
        saveFilters()
        loadInvoices()
    }
    
    public func refresh() {
        loadInvoices()
    }
    
    public func loadInvoices() {
        setLoading(true)
        repo.fetchInvoices(with: filterState) { [weak self] result in
            guard let self = self else { return }
            self.setLoading(false)
            switch result {
            case .success(let rawInvoices):
                let mapped = self.mapper.mapInvoices(rawInvoices)
                self.invoices = mapped
            case .failure(let error):
                self.currentError = error
                DispatchQueue.main.async {
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    public func loadInvoiceDetails(for id: String) {
        setLoading(true)
        repo.fetchInvoiceDetails(invoiceId: id) { [weak self] result in
            guard let self = self else { return }
            self.setLoading(false)
            switch result {
            case .success(let rawDetail):
                let detail = self.mapper.mapInvoiceDetail(rawDetail)
                DispatchQueue.main.async {
                    self.onInvoiceDetailsUpdated?(detail)
                }
            case .failure(let error):
                self.currentError = error
                DispatchQueue.main.async {
                    self.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    public func exportCurrentView(to format: ExportFormat) {
        exportService.export(invoices: invoices, format: format) { [weak self] result in
            switch result {
            case .success(_):
                DispatchQueue.main.async {
                    self?.onExportCompleted?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    public func printInvoices(_ invoices: [InvoiceDto], kpiData: InvoiceKPIData) {
        printService.print(invoices: invoices, kpi: kpiData) { [weak self] result in
            switch result {
            case .success(_):
                DispatchQueue.main.async {
                    self?.onPrintCompleted?()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self?.onError?(error.localizedDescription)
                }
            }
        }
    }
    
    private func setLoading(_ loading: Bool) {
        DispatchQueue.main.async {
            self.onLoadingStateChanged?(loading)
        }
    }
    
    private func computeAndPublishKPI() {
        let kpi = computeKPI(from: invoices)
        self.kpiData = kpi
        DispatchQueue.main.async {
            self.onKPIUpdated?()
        }
    }
    
    private func computeKPI(from invoices: [InvoiceDto]) -> InvoiceKPIData {
        let count = invoices.count
        var totalAmount = Decimal(0)
        for inv in invoices {
            if let value = (inv.total as? Decimal) {
                totalAmount += value
            } else if let value = (inv.total as? NSDecimalNumber) {
                totalAmount += value.decimalValue
            } else if let value = (inv.total as? Double) {
                totalAmount += Decimal(value)
            } else if let value = (inv.total as? Float) {
                totalAmount += Decimal(Double(value))
            } else {
                // Unable to parse, skip
            }
        }
        let rawAverage = count > 0 ? totalAmount / Decimal(count) : Decimal(0)
        let totalRounded = roundedDecimal(totalAmount, scale: 2)
        let averageRounded = roundedDecimal(rawAverage, scale: 2)
        return InvoiceKPIData(totalInvoices: count, totalAmount: totalRounded, averageInvoice: averageRounded)
    }
    
    private func roundedDecimal(_ value: Decimal, scale: Int) -> Decimal {
        let ns = NSDecimalNumber(decimal: value)
        let doubleVal = ns.doubleValue
        let factor = pow(10.0, Double(scale))
        let rounded = (doubleVal * factor).rounded() / factor
        return Decimal(rounded)
    }
}