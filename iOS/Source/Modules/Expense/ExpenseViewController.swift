package com.example.expense
import UIKit

struct Category {
    let id: String
    let name: String
}

struct Vendor {
    let id: String
    let name: String
}

class Expense {
    let id: String
    var amount: Double
    var date: Date
    var category: Category
    var vendor: Vendor
    var notes: String?
    
    init(id: String = UUID().uuidString, amount: Double, date: Date, category: Category, vendor: Vendor, notes: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.vendor = vendor
        self.notes = notes
    }
}

enum Period {
    case today
    case week
    case month
}

protocol ExpenseRepoProtocol {
    func save(_ expense: Expense, completion: @escaping (Result<Void, Error>) -> Void)
    func totalFor(period: Period) -> Double
}

protocol CategoryRepoProtocol {
    func fetchAll() -> [Category]
}

protocol VendorRepoProtocol {
    func fetchAll() -> [Vendor]
}

protocol KPIServiceProtocol {
    func refreshDashboard()
}

extension Notification.Name {
    static let expenseDidSave = Notification.Name("expenseDidSave")
}

struct FillEntity {
    enum ValidationError: LocalizedError {
        case missingAmount
        case invalidAmount
        case missingCategory
        case missingVendor
        
        var errorDescription: String? {
            switch self {
            case .missingAmount:
                return NSLocalizedString("expense_error_missing_amount", value: "Please enter a valid amount.", comment: "")
            case .invalidAmount:
                return NSLocalizedString("expense_error_invalid_amount", value: "Please enter a valid amount.", comment: "")
            case .missingCategory:
                return NSLocalizedString("expense_error_missing_category", value: "Please select a category.", comment: "")
            case .missingVendor:
                return NSLocalizedString("expense_error_missing_vendor", value: "Please select a vendor.", comment: "")
            }
        }
    }
    
    static func expenseFromUI(amountText: String?, date: Date, category: Category?, vendor: Vendor?, notes: String?) -> Result<Expense, ValidationError> {
        guard let category = category else { return .failure(.missingCategory) }
        guard let vendor = vendor else { return .failure(.missingVendor) }
        guard let amountText = amountText, !amountText.trimmingCharacters(in: .whitespaces).isEmpty else { return .failure(.missingAmount) }
        
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        if let number = formatter.number(from: amountText) {
            let amt = number.doubleValue
            if amt <= 0 {
                return .failure(.invalidAmount)
            }
            let expense = Expense(amount: amt, date: date, category: category, vendor: vendor, notes: notes)
            return .success(expense)
        } else {
            return .failure(.invalidAmount)
        }
    }
}

final class DefaultExpenseRepo: ExpenseRepoProtocol {
    private var storage: [Expense] = []
    
    func save(_ expense: Expense, completion: @escaping (Result<Void, Error>) -> Void) {
        storage.append(expense)
        DispatchQueue.main.async {
            completion(.success(()))
        }
    }
    
    func totalFor(period: Period) -> Double {
        let calendar = Calendar.current
        let now = Date()
        let filtered: [Expense] = storage.filter { exp in
            switch period {
            case .today:
                return calendar.isDate(exp.date, inSameDayAs: now)
            case .week:
                return calendar.isDate(exp.date, equalTo: now, toGranularity: .weekOfYear)
            case .month:
                return calendar.isDate(exp.date, equalTo: now, toGranularity: .month)
            }
        }
        return filtered.reduce(0.0) { $0 + $1.amount }
    }
}

final class DefaultCategoryRepo: CategoryRepoProtocol {
    func fetchAll() -> [Category] {
        return [
            Category(id: "c1", name: "Food"),
            Category(id: "c2", name: "Travel"),
            Category(id: "c3", name: "Office"),
            Category(id: "c4", name: "Utilities")
        ]
    }
}

final class DefaultVendorRepo: VendorRepoProtocol {
    func fetchAll() -> [Vendor] {
        return [
            Vendor(id: "v1", name: "Vendor A"),
            Vendor(id: "v2", name: "Vendor B"),
            Vendor(id: "v3", name: "Vendor C")
        ]
    }
}

final class DefaultKPIService: KPIServiceProtocol {
    func refreshDashboard() {
        // No-op for placeholder
    }
}

extension KPIServiceProtocol {
    func fetchInsight(period: Period, expenseRepo: ExpenseRepoProtocol) -> String {
        let total = expenseRepo.totalFor(period: period)
        return String(format: "Insights: Total %.2f", total)
    }
}

final class ExpenseViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    private let amountField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("expense_placeholder_amount", value: "Amount", comment: "")
        tf.borderStyle = .roundedRect
        tf.keyboardType = .decimalPad
        return tf
    }()
    
    private let datePicker: UIDatePicker = {
        let dp = UIDatePicker()
        dp.datePickerMode = .date
        if #available(iOS 13.4, *) {
            dp.preferredDatePickerStyle = .wheels
        }
        return dp
    }()
    
    private let categoryPicker: UIPickerView = UIPickerView()
    private let vendorPicker: UIPickerView = UIPickerView()
    
    private let notesView: UITextView = {
        let tv = UITextView()
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.layer.borderWidth = 1.0
        tv.layer.cornerRadius = 8
        tv.font = UIFont.systemFont(ofSize: 14)
        return tv
    }()
    
    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("expense_button_save", value: "Save", comment: ""), for: .normal)
        return btn
    }()
    
    private let totalLabel: UILabel = {
        let lbl = UILabel()
        lbl.textAlignment = .center
        lbl.font = UIFont.boldSystemFont(ofSize: 16)
        lbl.text = "Total: 0.00"
        return lbl
    }()
    
    private let periodSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: [
            NSLocalizedString("expense_period_today", value: "Today", comment: ""),
            NSLocalizedString("expense_period_week", value: "This Week", comment: ""),
            NSLocalizedString("expense_period_month", value: "This Month", comment: "")
        ])
        sc.selectedSegmentIndex = 0
        return sc
    }()
    
    private let chartView: UIView = {
        let v = UIView()
        v.layer.borderColor = UIColor.systemGray4.cgColor
        v.layer.borderWidth = 1.0
        v.layer.cornerRadius = 8
        return v
    }()
    
    private let insightsLabel: UILabel = {
        let l = UILabel()
        l.font = UIFont.systemFont(ofSize: 12)
        l.textColor = .secondaryLabel
        l.textAlignment = .center
        l.numberOfLines = 0
        l.text = ""
        return l
    }()
    
    private var categories: [Category] = []
    private var vendors: [Vendor] = []
    
    private var selectedCategory: Category?
    private var selectedVendor: Vendor?
    
    private let expenseRepo: ExpenseRepoProtocol
    private let categoryRepo: CategoryRepoProtocol
    private let vendorRepo: VendorRepoProtocol
    private let kpiService: KPIServiceProtocol
    
    init(expenseRepo: ExpenseRepoProtocol? = nil,
         categoryRepo: CategoryRepoProtocol? = nil,
         vendorRepo: VendorRepoProtocol? = nil,
         kpiService: KPIServiceProtocol? = nil) {
        self.expenseRepo = expenseRepo ?? DefaultExpenseRepo()
        self.categoryRepo = categoryRepo ?? DefaultCategoryRepo()
        self.vendorRepo = vendorRepo ?? DefaultVendorRepo()
        self.kpiService = kpiService ?? DefaultKPIService()
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.expenseRepo = DefaultExpenseRepo()
        self.categoryRepo = DefaultCategoryRepo()
        self.vendorRepo = DefaultVendorRepo()
        self.kpiService = DefaultKPIService()
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadInitialData()
        updateTotalForCurrentPeriod()
        registerNotifications()
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
    }
    
    private func setupUI() {
        let amountRow = createRow(label: NSLocalizedString("expense_label_amount", value: "Amount", comment: ""), field: amountField)
        let dateRow = createRow(label: NSLocalizedString("expense_label_date", value: "Date", comment: ""), field: datePicker)
        let categoryRow = createRow(label: NSLocalizedString("expense_label_category", value: "Category", comment: ""), field: categoryPicker)
        let vendorRow = createRow(label: NSLocalizedString("expense_label_vendor", value: "Vendor", comment: ""), field: vendorPicker)
        let notesRow = createRow(label: NSLocalizedString("expense_label_notes", value: "Notes", comment: ""), field: notesView)
        
        categoryPicker.dataSource = self
        categoryPicker.delegate = self
        vendorPicker.dataSource = self
        vendorPicker.delegate = self
        
        let summaryStack = UIStackView(arrangedSubviews: [totalLabel, periodSegmentedControl])
        summaryStack.axis = .vertical
        summaryStack.spacing = 8
        summaryStack.alignment = .fill
        
        chartView.addSubview(insightsLabel)
        insightsLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            insightsLabel.leadingAnchor.constraint(equalTo: chartView.leadingAnchor, constant: 8),
            insightsLabel.trailingAnchor.constraint(equalTo: chartView.trailingAnchor, constant: -8),
            insightsLabel.topAnchor.constraint(equalTo: chartView.topAnchor, constant: 8),
            insightsLabel.bottomAnchor.constraint(equalTo: chartView.bottomAnchor, constant: -8)
        ])
        
        let mainStack = UIStackView(arrangedSubviews: [
            amountRow,
            dateRow,
            categoryRow,
            vendorRow,
            notesRow,
            saveButton,
            summaryStack,
            chartView
        ])
        mainStack.axis = .vertical
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            chartView.heightAnchor.constraint(equalToConstant: 120)
        ])
        amountField.heightAnchor.constraint(equalToConstant: 40).isActive = true
        notesView.heightAnchor.constraint(equalToConstant: 100).isActive = true
    }
    
    private func createRow(label: String, field: UIView) -> UIStackView {
        let labelView = UILabel()
        labelView.text = label
        labelView.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        labelView.setContentHuggingPriority(.required, for: .horizontal)
        
        let stack = UIStackView(arrangedSubviews: [labelView, field])
        stack.axis = .vertical
        stack.spacing = 6
        return stack
    }
    
    private func loadInitialData() {
        categories = categoryRepo.fetchAll()
        vendors = vendorRepo.fetchAll()
        if let firstCat = categories.first {
            selectedCategory = firstCat
        }
        if let firstVendor = vendors.first {
            selectedVendor = firstVendor
        }
        categoryPicker.reloadAllComponents()
        vendorPicker.reloadAllComponents()
        if categories.count > 0 {
            categoryPicker.selectRow(0, inComponent: 0, animated: false)
            selectedCategory = categories[0]
        }
        if vendors.count > 0 {
            vendorPicker.selectRow(0, inComponent: 0, animated: false)
            selectedVendor = vendors[0]
        }
    }
    
    @objc private func saveButtonTapped() {
        let date = datePicker.date
        let notes = notesView.text
        let amountText = amountField.text
        
        let result = FillEntity.expenseFromUI(amountText: amountText, date: date, category: selectedCategory, vendor: selectedVendor, notes: notes)
        switch result {
        case .success(let expense):
            expenseRepo.save(expense) { [weak self] res in
                switch res {
                case .success():
                    DispatchQueue.main.async {
                        self?.presentSuccessAndReset(expense: expense)
                    }
                case .failure(let error):
                    DispatchQueue.main.async {
                        self?.presentError(message: error.localizedDescription)
                    }
                }
            }
        case .failure(let validationError):
            presentError(message: validationError.errorDescription ?? "Validation error.")
        }
    }
    
    @objc private func periodChanged() {
        updateTotalForCurrentPeriod()
    }
    
    private func updateTotalForCurrentPeriod() {
        let period: Period
        switch periodSegmentedControl.selectedSegmentIndex {
        case 0: period = .today
        case 1: period = .week
        default: period = .month
        }
        let total = expenseRepo.totalFor(period: period)
        totalLabel.text = String(format: "Total: %.2f", total)
        let insights = kpiService.fetchInsight(period: period, expenseRepo: expenseRepo)
        insightsLabel.text = insights
    }
    
    private func presentError(message: String) {
        let alert = UIAlertController(title: NSLocalizedString("expense_error_title", value: "Error", comment: ""), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("expense_button_ok", value: "OK", comment: ""), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    private func presentSuccessAndReset(expense: Expense) {
        let alert = UIAlertController(title: NSLocalizedString("expense_success_title", value: "Success", comment: ""), message: NSLocalizedString("expense_saved_message", value: "Expense saved successfully.", comment: ""), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("expense_button_ok", value: "OK", comment: ""), style: .default, handler: { [weak self] _ in
            self?.resetForm()
        }))
        present(alert, animated: true, completion: nil)
        
        NotificationCenter.default.post(name: .expenseDidSave, object: expense)
        kpiService.refreshDashboard()
        updateTotalForCurrentPeriod()
    }
    
    private func resetForm() {
        amountField.text = ""
        notesView.text = ""
        datePicker.date = Date()
        if categories.count > 0 {
            categoryPicker.selectRow(0, inComponent: 0, animated: true)
            selectedCategory = categories[0]
        }
        if vendors.count > 0 {
            vendorPicker.selectRow(0, inComponent: 0, animated: true)
            selectedVendor = vendors[0]
        }
    }
    
    private func registerNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleExpenseSavedNotification(_:)), name: .expenseDidSave, object: nil)
    }
    
    @objc private func handleExpenseSavedNotification(_ notification: Notification) {
        updateTotalForCurrentPeriod()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == categoryPicker {
            return categories.count
        } else if pickerView == vendorPicker {
            return vendors.count
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == categoryPicker {
            return categories[row].name
        } else if pickerView == vendorPicker {
            return vendors[row].name
        }
        return nil
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == categoryPicker {
            selectedCategory = categories[row]
        } else if pickerView == vendorPicker {
            selectedVendor = vendors[row]
        }
    }
}