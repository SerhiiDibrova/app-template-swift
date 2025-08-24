import UIKit

struct ActivityRowViewModel {
    let id: String
    let date: Date
    let reference: String
    let customerOrItem: String
    let amount: Decimal
    let status: String
}

protocol RecentActivitiesDataSourceDelegate: AnyObject {
    func didSelect(activity: ActivityRowViewModel)
    func didRequestViewDetails(for activity: ActivityRowViewModel)
    func loadMoreActivitiesIfNeeded()
}

class ActivityCell: UITableViewCell {
    static let reuseIdentifier = "ActivityCell"

    private let dateLabel = UILabel()
    private let referenceLabel = UILabel()
    private let customerLabel = UILabel()
    private let amountLabel = UILabel()
    private let statusBadge = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        dateLabel.font = UIFont.systemFont(ofSize: 14)
        referenceLabel.font = UIFont.systemFont(ofSize: 14)
        customerLabel.font = UIFont.systemFont(ofSize: 14)
        amountLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        statusBadge.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        statusBadge.textColor = .white
        statusBadge.textAlignment = .center
        statusBadge.layer.cornerRadius = 10
        statusBadge.layer.masksToBounds = true

        dateLabel.setContentHuggingPriority(.required, for: .horizontal)
        referenceLabel.setContentHuggingPriority(.required, for: .horizontal)
        amountLabel.setContentHuggingPriority(.required, for: .horizontal)
        statusBadge.setContentHuggingPriority(.required, for: .horizontal)

        let views = [dateLabel, referenceLabel, customerLabel, amountLabel, statusBadge]
        for v in views {
            v.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(v)
        }

        let padding: CGFloat = 12
        NSLayoutConstraint.activate([
            dateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            dateLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            referenceLabel.leadingAnchor.constraint(equalTo: dateLabel.trailingAnchor, constant: 8),
            referenceLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            customerLabel.leadingAnchor.constraint(equalTo: referenceLabel.trailingAnchor, constant: 8),
            customerLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            amountLabel.leadingAnchor.constraint(equalTo: customerLabel.trailingAnchor, constant: 8),
            amountLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            statusBadge.leadingAnchor.constraint(equalTo: amountLabel.trailingAnchor, constant: 8),
            statusBadge.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -padding),
            statusBadge.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
        ])
    }

    func configure(with viewModel: ActivityRowViewModel, currencyFormatter: NumberFormatter) {
        dateLabel.text = Self.dateFormatter.string(from: viewModel.date)
        referenceLabel.text = viewModel.reference
        customerLabel.text = viewModel.customerOrItem
        let amountNumber = NSDecimalNumber(decimal: viewModel.amount)
        amountLabel.text = currencyFormatter.string(from: amountNumber)
        statusBadge.text = viewModel.status
        statusBadge.backgroundColor = Self.colorForStatus(viewModel.status)

        // Accessibility
        let accessible = "Date \(Self.dateFormatter.string(from: viewModel.date)); Reference \(viewModel.reference); Customer/Item \(viewModel.customerOrItem); Amount \(amountLabel.text ?? ""); Status \(viewModel.status)"
        self.isAccessibilityElement = true
        self.accessibilityLabel = accessible
        self.accessibilityHints = "Double tap to view details"
    }

    private static func colorForStatus(_ status: String) -> UIColor {
        let s = status.lowercased()
        if s.contains("completed") || s.contains("done") || s.contains("success") {
            return UIColor.systemGreen
        } else if s.contains("pending") {
            return UIColor.systemYellow
        } else if s.contains("failed") || s.contains("error") {
            return UIColor.systemRed
        } else {
            return UIColor.systemGray
        }
    }

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()
}

class RecentActivitiesDataSource: NSObject, UITableViewDataSource, UITableViewDelegate {
    private weak var tableView: UITableView?
    private var items: [ActivityRowViewModel] = []
    private let supportsInRowActions: Bool
    weak var delegate: RecentActivitiesDataSourceDelegate?

    private var hasMoreData: Bool = false

    private enum SortColumn { case date, reference, customer, amount, status }
    private var currentSortColumn: SortColumn = .date
    private var isSortAscending: Bool = true

    private let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        return nf
    }()

    // Header sort buttons
    private var dateSortButton: UIButton!
    private var referenceSortButton: UIButton!
    private var customerSortButton: UIButton!
    private var amountSortButton: UIButton!
    private var statusSortButton: UIButton!

    init(tableView: UITableView, supportsInRowActions: Bool = true) {
        self.tableView = tableView
        self.supportsInRowActions = supportsInRowActions
        super.init()
        setupTableView()
        tableView.tableFooterView = UIView(frame: .zero)
        tableView.tableHeaderView = createHeaderView()
        updateHeaderSortIndicators()
    }

    private func setupTableView() {
        tableView?.dataSource = self
        tableView?.delegate = self
        tableView?.register(ActivityCell.self, forCellReuseIdentifier: ActivityCell.reuseIdentifier)
        if #available(iOS 11.0, *) {
            tableView?.contentInsetAdjustmentBehavior = .automatic
        }
    }

    func updateData(_ data: [ActivityRowViewModel], hasMore: Bool = false) {
        self.items = data
        self.hasMoreData = hasMore
        sortData()
        tableView?.reloadData()
    }

    // MARK: - Sorting

    private func compare<T: Comparable>(_ lhs: T, _ rhs: T) -> Bool {
        return isSortAscending ? lhs < rhs : lhs > rhs
    }

    private func sortData() {
        items.sort { (a, b) -> Bool in
            switch currentSortColumn {
            case .date:
                if a.date != b.date {
                    return compare(a.date, b.date)
                } else {
                    return compare(a.id, b.id)
                }
            case .reference:
                if a.reference != b.reference {
                    return compare(a.reference, b.reference)
                } else {
                    return compare(a.id, b.id)
                }
            case .customer:
                if a.customerOrItem != b.customerOrItem {
                    return compare(a.customerOrItem, b.customerOrItem)
                } else {
                    return compare(a.id, b.id)
                }
            case .amount:
                if a.amount != b.amount {
                    return compare(a.amount, b.amount)
                } else {
                    return compare(a.id, b.id)
                }
            case .status:
                if a.status != b.status {
                    return compare(a.status, b.status)
                } else {
                    return compare(a.id, b.id)
                }
            }
        }
    }

    @objc private func sortButtonTapped(_ sender: UIButton) {
        switch sender {
        case dateSortButton:
            toggleSort(to: .date)
        case referenceSortButton:
            toggleSort(to: .reference)
        case customerSortButton:
            toggleSort(to: .customer)
        case amountSortButton:
            toggleSort(to: .amount)
        case statusSortButton:
            toggleSort(to: .status)
        default:
            break
        }
        updateHeaderSortIndicators()
        sortData()
        tableView?.reloadData()
    }

    private func toggleSort(to column: SortColumn) {
        if currentSortColumn == column {
            isSortAscending.toggle()
        } else {
            currentSortColumn = column
            isSortAscending = true
        }
    }

    private func updateHeaderSortIndicators() {
        // Update titles with sort indicators
        func titleFor(_ column: SortColumn) -> String {
            let base: String
            switch column {
            case .date: base = "Date"
            case .reference: base = "Reference"
            case .customer: base = "Customer/Item"
            case .amount: base = "Amount"
            case .status: base = "Status"
            }
            if currentSortColumn == column {
                return base + (isSortAscending ? " ▲" : " ▼")
            } else {
                return base
            }
        }
        dateSortButton.setTitle(titleFor(.date), for: .normal)
        referenceSortButton.setTitle(titleFor(.reference), for: .normal)
        customerSortButton.setTitle(titleFor(.customer), for: .normal)
        amountSortButton.setTitle(titleFor(.amount), for: .normal)
        statusSortButton.setTitle(titleFor(.status), for: .normal)
    }

    private func createHeaderView() -> UIView {
        let headerHeight: CGFloat = 44
        let headerView = UIView(frame: CGRect(x: 0, y: 0, width: 0, height: headerHeight))
        headerView.backgroundColor = UIColor.systemGroupedBackground

        dateSortButton = UIButton(type: .system)
        referenceSortButton = UIButton(type: .system)
        customerSortButton = UIButton(type: .system)
        amountSortButton = UIButton(type: .system)
        statusSortButton = UIButton(type: .system)

        let buttons = [dateSortButton, referenceSortButton, customerSortButton, amountSortButton, statusSortButton]
        for b in buttons {
            b?.translatesAutoresizingMaskIntoConstraints = false
            b?.titleLabel?.font = UIFont.systemFont(ofSize: 13, weight: .semibold)
            b?.setTitleColor(.label, for: .normal)
            // Accessibility for header buttons
            b?.isAccessibilityElement = true
            b?.accessibilityTraits = .button
        }

        dateSortButton.addTarget(self, action: #selector(sortButtonTapped(_:)), for: .touchUpInside)
        referenceSortButton.addTarget(self, action: #selector(sortButtonTapped(_:)), for: .touchUpInside)
        customerSortButton.addTarget(self, action: #selector(sortButtonTapped(_:)), for: .touchUpInside)
        amountSortButton.addTarget(self, action: #selector(sortButtonTapped(_:)), for: .touchUpInside)
        statusSortButton.addTarget(self, action: #selector(sortButtonTapped(_:)), for: .touchUpInside)

        dateSortButton.setTitle("Date", for: .normal)
        referenceSortButton.setTitle("Reference", for: .normal)
        customerSortButton.setTitle("Customer/Item", for: .normal)
        amountSortButton.setTitle("Amount", for: .normal)
        statusSortButton.setTitle("Status", for: .normal)

        // Accessibility labels and hints
        dateSortButton.accessibilityLabel = "Sort by Date"
        dateSortButton.accessibilityHint = "Double tap to sort by date"
        referenceSortButton.accessibilityLabel = "Sort by Reference"
        referenceSortButton.accessibilityHint = "Double tap to sort by reference"
        customerSortButton.accessibilityLabel = "Sort by Customer or Item"
        customerSortButton.accessibilityHint = "Double tap to sort by customer or item"
        amountSortButton.accessibilityLabel = "Sort by Amount"
        amountSortButton.accessibilityHint = "Double tap to sort by amount"
        statusSortButton.accessibilityLabel = "Sort by Status"
        statusSortButton.accessibilityHint = "Double tap to sort by status"

        let stack = UIStackView(arrangedSubviews: buttons.compactMap { $0 })
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.alignment = .center
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: headerView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: headerView.bottomAnchor)
        ])

        return headerView
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: ActivityCell.reuseIdentifier, for: indexPath) as? ActivityCell else {
            return UITableViewCell()
        }
        let item = items[indexPath.row]
        cell.configure(with: item, currencyFormatter: currencyFormatter)

        // Alternating shading
        if indexPath.row % 2 == 0 {
            cell.contentView.backgroundColor = UIColor(white: 0.97, alpha: 1.0)
        } else {
            cell.contentView.backgroundColor = UIColor.white
        }

        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = items[indexPath.row]
        delegate?.didSelect(activity: item)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        if supportsInRowActions, indexPath.row < items.count {
            let action = UIContextualAction(style: .normal, title: "View Details") { [weak self] (action, view, completion) in
                guard let self = self else { return }
                let item = self.items[indexPath.row]
                self.delegate?.didRequestViewDetails(for: item)
                completion(true)
            }
            action.backgroundColor = UIColor.systemBlue
            return UISwipeActionsConfiguration(actions: [action])
        }
        return nil
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        if indexPath.row == items.count - 1 && hasMoreData {
            delegate?.loadMoreActivitiesIfNeeded()
        }
    }

    // Expose a public helper to expose current sort state if needed
    func currentSortState() -> (column: SortColumn, ascending: Bool) {
        return (currentSortColumn, isSortAscending)
    }
}