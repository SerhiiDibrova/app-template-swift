package FilterBarView.swift
import UIKit

public enum FilterStatus: Int {
    case all = 0
    case paid
    case unpaid
    case overdue
}

public struct InvoiceFilterState {
    public var fromDate: Date
    public var toDate: Date
    public var searchText: String?
    public var status: FilterStatus

    public init(fromDate: Date, toDate: Date, searchText: String? = nil, status: FilterStatus = .all) {
        self.fromDate = fromDate
        self.toDate = toDate
        self.searchText = searchText
        self.status = status
    }
}

public protocol FilterBarViewDelegate: AnyObject {
    func filterBar(_ filterBar: FilterBarView, didApplyFilters filters: InvoiceFilterState)
    func filterBar(_ filterBar: FilterBarView, stateDidChange filters: InvoiceFilterState)
}

public final class FilterBarView: UIView {

    // MARK: - Public properties

    public weak var delegate: FilterBarViewDelegate?

    public var onApply: ((InvoiceFilterState) -> Void)?
    public var onStateChanged: ((InvoiceFilterState) -> Void)?

    // Debounce for search changes
    public var searchDebounceInterval: TimeInterval = 0

    // MARK: - Private UI

    private let fromLabel = UILabel()
    private let toLabel = UILabel()

    private let fromDatePicker = UIDatePicker()
    private let toDatePicker = UIDatePicker()

    private let searchTextField = UITextField()

    private let statusLabel = UILabel()
    private let statusSegmentedControl = UISegmentedControl(items: [
        NSLocalizedString("All", comment: ""),
        NSLocalizedString("Paid", comment: ""),
        NSLocalizedString("Unpaid", comment: ""),
        NSLocalizedString("Overdue", comment: "")
    ])

    private let applyButton = UIButton(type: .system)

    // Layout helpers
    private let mainStackView = UIStackView()
    private let dateStackView = UIStackView()
    private let fromStackView = UIStackView()
    private let toStackView = UIStackView()
    private let searchStackView = UIStackView()
    private let statusStackView = UIStackView()

    private var searchDebounceWorkItem: DispatchWorkItem?

    // MARK: - Init

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        configureInitialValues()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        configureInitialValues()
    }

    // MARK: - Public API

    public func currentFilterState() -> InvoiceFilterState {
        let fromDate = fromDatePicker.date
        let toDate = toDatePicker.date
        let searchText = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let statusIndex = statusSegmentedControl.selectedSegmentIndex
        let status = FilterStatus(rawValue: max(0, min(3, statusIndex))) ?? .all

        return InvoiceFilterState(fromDate: fromDate, toDate: toDate, searchText: (searchText?.isEmpty ?? true) ? nil : searchText, status: status)
    }

    // MARK: - Private setup

    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false

        // Appearance
        layer.cornerRadius = 8
        layer.borderWidth = 1
        layer.borderColor = UIColor.systemGray4.cgColor
        backgroundColor = UIColor.systemBackground

        // Date pickers
        fromDatePicker.datePickerMode = .date
        toDatePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            fromDatePicker.preferredDatePickerStyle = .wheels
            toDatePicker.preferredDatePickerStyle = .wheels
        }

        // Labels (visible text)
        fromLabel.text = NSLocalizedString("From", comment: "From date label")
        toLabel.text = NSLocalizedString("To", comment: "To date label")
        fromLabel.font = UIFont.systemFont(ofSize: 14)
        toLabel.font = UIFont.systemFont(ofSize: 14)
        fromLabel.textColor = .label
        toLabel.textColor = .label
        fromLabel.accessibilityLabel = NSLocalizedString("From date label", comment: "")
        toLabel.accessibilityLabel = NSLocalizedString("To date label", comment: "")

        // Search
        searchTextField.placeholder = NSLocalizedString("Enter invoice number, customer, or notes", comment: "")
        searchTextField.clearButtonMode = .whileEditing
        searchTextField.borderStyle = .roundedRect
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)
        searchTextField.accessibilityLabel = NSLocalizedString("Search text field", comment: "")

        // Status
        statusLabel.text = NSLocalizedString("Status", comment: "")
        statusLabel.accessibilityLabel = NSLocalizedString("Status label", comment: "")

        // Apply
        applyButton.setTitle(NSLocalizedString("Apply", comment: ""), for: .normal)
        applyButton.addTarget(self, action: #selector(applyButtonTapped), for: .touchUpInside)
        applyButton.accessibilityLabel = NSLocalizedString("Apply filters", comment: "")

        // Status segmented control
        statusSegmentedControl.selectedSegmentIndex = 0
        statusSegmentedControl.accessibilityLabel = NSLocalizedString("Status selection", comment: "")

        // Stack setup
        mainStackView.axis = .horizontal
        mainStackView.alignment = .center
        mainStackView.distribution = .fill
        mainStackView.spacing = 12
        mainStackView.translatesAutoresizingMaskIntoConstraints = false

        dateStackView.axis = .vertical
        dateStackView.spacing = 6
        dateStackView.alignment = .fill
        dateStackView.translatesAutoresizingMaskIntoConstraints = false

        fromStackView.axis = .vertical
        fromStackView.spacing = 4
        fromStackView.alignment = .leading
        fromStackView.translatesAutoresizingMaskIntoConstraints = false
        fromStackView.addArrangedSubview(fromLabel)
        fromStackView.addArrangedSubview(fromDatePicker)

        toStackView.axis = .vertical
        toStackView.spacing = 4
        toStackView.alignment = .leading
        toStackView.translatesAutoresizingMaskIntoConstraints = false
        toStackView.addArrangedSubview(toLabel)
        toStackView.addArrangedSubview(toDatePicker)

        dateStackView.addArrangedSubview(fromStackView)
        dateStackView.addArrangedSubview(toStackView)

        searchStackView.axis = .vertical
        searchStackView.spacing = 6
        searchStackView.alignment = .fill
        searchStackView.translatesAutoresizingMaskIntoConstraints = false
        searchStackView.addArrangedSubview(searchTextField)

        statusStackView.axis = .vertical
        statusStackView.spacing = 6
        statusStackView.alignment = .fill
        statusStackView.translatesAutoresizingMaskIntoConstraints = false
        statusStackView.addArrangedSubview(statusLabel)
        statusStackView.addArrangedSubview(statusSegmentedControl)

        applyButton.translatesAutoresizingMaskIntoConstraints = false

        // Add to main stack
        mainStackView.addArrangedSubview(dateStackView)
        mainStackView.addArrangedSubview(searchStackView)
        mainStackView.addArrangedSubview(statusStackView)
        mainStackView.addArrangedSubview(applyButton)

        addSubview(mainStackView)

        // Constraints
        NSLayoutConstraint.activate([
            mainStackView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            mainStackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            mainStackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            mainStackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
        ])

        // Apply button height
        applyButton.heightAnchor.constraint(equalToConstant: 28).isActive = true
    }

    private func configureInitialValues() {
        // Default dates to today
        let today = Date()
        fromDatePicker.date = today
        toDatePicker.date = today
        // Default states are already set in setup
    }

    // MARK: - Actions

    @objc private func applyButtonTapped() {
        let state = currentFilterState()
        delegate?.filterBar(self, didApplyFilters: state)
        onApply?(state)
    }

    @objc private func searchTextChanged() {
        guard searchDebounceInterval > 0 else {
            // Notify immediately
            let state = currentFilterState()
            if let dlg = delegate {
                dlg.filterBar(self, stateDidChange: state)
            } else {
                onStateChanged?(state)
            }
            return
        }

        // Debounced notification
        searchDebounceWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in
            guard let self = self else { return }
            let state = self.currentFilterState()
            if let dlg = self.delegate {
                dlg.filterBar(self, stateDidChange: state)
            } else {
                self.onStateChanged?(state)
            }
        }
        searchDebounceWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + searchDebounceInterval, execute: item)
    }
}