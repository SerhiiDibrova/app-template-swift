package InvoiceReport

import UIKit

struct CustomerDto {
    let name: String
    let address: String
    let email: String
    let phone: String
}

struct InvoiceLineItemDto {
    let description: String
    let quantity: Int
    let unitPrice: Double
    let lineTotal: Double
}

struct InvoiceDetailDto {
    let customer: CustomerDto
    let invoiceNumber: String
    let invoiceDate: Date
    let dueDate: Date
    let status: String
    let lineItems: [InvoiceLineItemDto]
    let subtotal: Double
    let tax: Double
    let total: Double
}

class InvoiceDetailView: UIView, UITableViewDataSource, UITableViewDelegate {

    private let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.maximumFractionDigits = 2
        nf.minimumFractionDigits = 2
        return nf
    }()

    private let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        return df
    }()

    private let noSelectionLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = NSLocalizedString("No invoice selected", comment: "")
        lbl.textAlignment = .center
        lbl.numberOfLines = 0
        lbl.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private let contentContainer: UIStackView = {
        let sv = UIStackView()
        sv.axis = .vertical
        sv.spacing = 12
        sv.alignment = .fill
        sv.translatesAutoresizingMaskIntoConstraints = false
        return sv
    }()

    private let customerSectionView: UIView = {
        let v = UIView()
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor.lightGray.cgColor
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let invoiceSectionView: UIView = {
        let v = UIView()
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor.lightGray.cgColor
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let lineItemsSectionView: UIView = {
        let v = UIView()
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor.lightGray.cgColor
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let summarySectionView: UIView = {
        let v = UIView()
        v.layer.borderWidth = 1
        v.layer.borderColor = UIColor.lightGray.cgColor
        v.layer.cornerRadius = 8
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()

    private let customerNameValueLabel = UILabel()
    private let customerAddressValueLabel = UILabel()
    private let customerEmailValueLabel = UILabel()
    private let customerPhoneValueLabel = UILabel()

    private let invoiceNumberValueLabel = UILabel()
    private let invoiceDateValueLabel = UILabel()
    private let dueDateValueLabel = UILabel()
    private let statusValueLabel = UILabel()

    private let itemsTableView = UITableView(frame: .zero, style: .plain)

    private var lineItems: [InvoiceLineItemDto] = []
    private let emptyLineItemsMessage = NSLocalizedString("No line items", comment: "")

    private let lineItemsHeaderView = UIView()

    private var lineItemsTableHeightConstraint: NSLayoutConstraint?

    private let headerStackView = UIStackView()

    private var isEmptyState: Bool = true

    private let subtotalValueLabel = UILabel()
    private let taxValueLabel = UILabel()
    private let totalValueLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        backgroundColor = .systemBackground
        translatesAutoresizingMaskIntoConstraints = false

        addSubview(noSelectionLabel)
        addSubview(contentContainer)

        NSLayoutConstraint.activate([
            noSelectionLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            noSelectionLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            noSelectionLabel.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 16),
            noSelectionLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -16),

            contentContainer.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            contentContainer.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            contentContainer.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            contentContainer.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -12),
        ])

        contentContainer.addArrangedSubview(customerSectionView)
        setupCustomerSection()
        contentContainer.addArrangedSubview(invoiceSectionView)
        setupInvoiceSection()
        contentContainer.addArrangedSubview(lineItemsSectionView)
        setupLineItemsSection()
        contentContainer.addArrangedSubview(summarySectionView)
        setupSummarySection()

        showEmptyState()
        isAccessibilityElement = false
    }

    private func makeSectionHeader(_ title: String) -> UILabel {
        let label = UILabel()
        label.text = title
        label.font = UIFont.boldSystemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    private func createFieldRow(fieldName: String, valueLabel: UILabel) -> UIStackView {
        let fieldNameLabel = UILabel()
        fieldNameLabel.text = fieldName
        fieldNameLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        fieldNameLabel.textColor = .label

        valueLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        valueLabel.textColor = .secondaryLabel

        let row = UIStackView(arrangedSubviews: [fieldNameLabel, valueLabel])
        row.axis = .horizontal
        row.spacing = 12
        row.alignment = .leading
        row.distribution = .fill
        row.translatesAutoresizingMaskIntoConstraints = false
        return row
    }

    private func setupCustomerSection() {
        let header = makeSectionHeader("Customer")
        customerNameValueLabel.numberOfLines = 1
        customerAddressValueLabel.numberOfLines = 1
        customerEmailValueLabel.numberOfLines = 1
        customerPhoneValueLabel.numberOfLines = 1

        let nameRow = createFieldRow(fieldName: "Customer", valueLabel: customerNameValueLabel)
        let addressRow = createFieldRow(fieldName: "Address", valueLabel: customerAddressValueLabel)
        let emailRow = createFieldRow(fieldName: "Email", valueLabel: customerEmailValueLabel)
        let phoneRow = createFieldRow(fieldName: "Phone", valueLabel: customerPhoneValueLabel)

        let stack = UIStackView(arrangedSubviews: [nameRow, addressRow, emailRow, phoneRow])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = customerSectionView
        container.addSubview(header)
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            header.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            stack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])

        customerSectionView.accessibilityLabel = "Customer Information"
        customerNameValueLabel.isAccessibilityElement = true
        customerNameValueLabel.accessibilityLabel = "Customer name"
        customerAddressValueLabel.isAccessibilityElement = true
        customerAddressValueLabel.accessibilityLabel = "Customer address"
        customerEmailValueLabel.isAccessibilityElement = true
        customerEmailValueLabel.accessibilityLabel = "Customer email"
        customerPhoneValueLabel.isAccessibilityElement = true
        customerPhoneValueLabel.accessibilityLabel = "Customer phone"
    }

    private func setupInvoiceSection() {
        let header = makeSectionHeader("Invoice metadata")
        invoiceNumberValueLabel.numberOfLines = 1
        invoiceDateValueLabel.numberOfLines = 1
        dueDateValueLabel.numberOfLines = 1
        statusValueLabel.numberOfLines = 1

        let numberRow = createFieldRow(fieldName: "Invoice Number", valueLabel: invoiceNumberValueLabel)
        let dateRow = createFieldRow(fieldName: "Invoice Date", valueLabel: invoiceDateValueLabel)
        let dueRow = createFieldRow(fieldName: "Due Date", valueLabel: dueDateValueLabel)
        let statusRow = createFieldRow(fieldName: "Status", valueLabel: statusValueLabel)

        let stack = UIStackView(arrangedSubviews: [numberRow, dateRow, dueRow, statusRow])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = invoiceSectionView
        container.addSubview(header)
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            header.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            stack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])

        invoiceSectionView.accessibilityLabel = "Invoice metadata"
        invoiceNumberValueLabel.isAccessibilityElement = true
        invoiceNumberValueLabel.accessibilityLabel = "Invoice number"
        invoiceDateValueLabel.isAccessibilityElement = true
        invoiceDateValueLabel.accessibilityLabel = "Invoice date"
        dueDateValueLabel.isAccessibilityElement = true
        dueDateValueLabel.accessibilityLabel = "Due date"
        statusValueLabel.isAccessibilityElement = true
        statusValueLabel.accessibilityLabel = "Status"
    }

    private func setupLineItemsSection() {
        let header = makeSectionHeader("Line items")

        lineItemsHeaderView.translatesAutoresizingMaskIntoConstraints = false
        let headerDesc = UILabel()
        headerDesc.text = "Description"
        headerDesc.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        headerDesc.textAlignment = .left
        headerDesc.translatesAutoresizingMaskIntoConstraints = false

        let headerQty = UILabel()
        headerQty.text = "Qty"
        headerQty.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        headerQty.textAlignment = .center
        headerQty.translatesAutoresizingMaskIntoConstraints = false

        let headerUnit = UILabel()
        headerUnit.text = "Unit Price"
        headerUnit.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        headerUnit.textAlignment = .right
        headerUnit.translatesAutoresizingMaskIntoConstraints = false

        let headerTotal = UILabel()
        headerTotal.text = "Line Total"
        headerTotal.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        headerTotal.textAlignment = .right
        headerTotal.translatesAutoresizingMaskIntoConstraints = false

        lineItemsHeaderView.addSubview(headerDesc)
        lineItemsHeaderView.addSubview(headerQty)
        lineItemsHeaderView.addSubview(headerUnit)
        lineItemsHeaderView.addSubview(headerTotal)

        NSLayoutConstraint.activate([
            headerDesc.leadingAnchor.constraint(equalTo: lineItemsHeaderView.leadingAnchor, constant: 8),
            headerDesc.topAnchor.constraint(equalTo: lineItemsHeaderView.topAnchor, constant: 6),
            headerDesc.bottomAnchor.constraint(equalTo: lineItemsHeaderView.bottomAnchor, constant: -6),
            headerDesc.widthAnchor.constraint(equalTo: lineItemsHeaderView.widthAnchor, multiplier: 0.5),

            headerQty.leadingAnchor.constraint(equalTo: headerDesc.trailingAnchor, constant: 8),
            headerQty.centerYAnchor.constraint(equalTo: headerDesc.centerYAnchor),
            headerQty.widthAnchor.constraint(equalToConstant: 60),

            headerUnit.leadingAnchor.constraint(equalTo: headerQty.trailingAnchor, constant: 8),
            headerUnit.centerYAnchor.constraint(equalTo: headerDesc.centerYAnchor),
            headerUnit.widthAnchor.constraint(equalToConstant: 110),

            headerTotal.leadingAnchor.constraint(equalTo: headerUnit.trailingAnchor, constant: 8),
            headerTotal.trailingAnchor.constraint(equalTo: lineItemsHeaderView.trailingAnchor, constant: -8),
            headerTotal.centerYAnchor.constraint(equalTo: headerDesc.centerYAnchor)
        ])

        lineItemsHeaderView.heightAnchor.constraint(equalToConstant: 34).isActive = true

        itemsTableView.translatesAutoresizingMaskIntoConstraints = false
        itemsTableView.dataSource = self
        itemsTableView.delegate = self
        itemsTableView.register(LineItemCell.self, forCellReuseIdentifier: LineItemCell.identifier)
        itemsTableView.separatorStyle = .none
        itemsTableView.isScrollEnabled = true

        let container = lineItemsSectionView
        container.addSubview(header)
        container.addSubview(lineItemsHeaderView)
        container.addSubview(itemsTableView)

        header.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            header.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            lineItemsHeaderView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 8),
            lineItemsHeaderView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 6),
            lineItemsHeaderView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -6),
            lineItemsHeaderView.heightAnchor.constraint(equalToConstant: 34),

            itemsTableView.topAnchor.constraint(equalTo: lineItemsHeaderView.bottomAnchor, constant: 0),
            itemsTableView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 6),
            itemsTableView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -6),
            itemsTableView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])

        lineItemsSectionView.accessibilityLabel = "Line items"

        lineItemsTableHeightConstraint = itemsTableView.heightAnchor.constraint(equalToConstant: 180)
        lineItemsTableHeightConstraint?.isActive = true
    }

    private func setupSummarySection() {
        let header = makeSectionHeader("Summary")

        subtotalValueLabel.font = UIFont.systemFont(ofSize: 14)
        subtotalValueLabel.textAlignment = .right
        taxValueLabel.font = UIFont.systemFont(ofSize: 14)
        taxValueLabel.textAlignment = .right
        totalValueLabel.font = UIFont.systemFont(ofSize: 14)
        totalValueLabel.textAlignment = .right

        let subtotalRow = createFieldRow(fieldName: "SubTotal", valueLabel: subtotalValueLabel)
        let taxRow = createFieldRow(fieldName: "Tax", valueLabel: taxValueLabel)
        let totalRow = createFieldRow(fieldName: "Total", valueLabel: totalValueLabel)

        subtotalValueLabel.isAccessibilityElement = true
        subtotalValueLabel.accessibilityLabel = "Subtotal value"
        taxValueLabel.isAccessibilityElement = true
        taxValueLabel.accessibilityLabel = "Tax value"
        totalValueLabel.isAccessibilityElement = true
        totalValueLabel.accessibilityLabel = "Total value"

        let stack = UIStackView(arrangedSubviews: [subtotalRow, taxRow, totalRow])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = summarySectionView
        container.addSubview(header)
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            header.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            header.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),

            stack.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 8),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 12),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12)
        ])

        summarySectionView.accessibilityLabel = "Summary totals"
    }

    // MARK: - Public API

    public func bindDetails(_ detail: InvoiceDetailDto) {
        customerNameValueLabel.text = detail.customer.name
        customerAddressValueLabel.text = detail.customer.address
        customerEmailValueLabel.text = detail.customer.email
        customerPhoneValueLabel.text = detail.customer.phone

        invoiceNumberValueLabel.text = detail.invoiceNumber
        invoiceDateValueLabel.text = dateFormatter.string(from: detail.invoiceDate)
        dueDateValueLabel.text = dateFormatter.string(from: detail.dueDate)
        statusValueLabel.text = detail.status

        lineItems = detail.lineItems
        itemsTableView.reloadData()

        let heightForItems = lineItems.isEmpty ? 44 : max(44, min(260, lineItems.count * 40))
        lineItemsTableHeightConstraint?.constant = heightForItems

        subtotalValueLabel.text = currencyFormatter.string(from: NSNumber(value: detail.subtotal))
        taxValueLabel.text = currencyFormatter.string(from: NSNumber(value: detail.tax))
        totalValueLabel.text = currencyFormatter.string(from: NSNumber(value: detail.total))

        showContentState()
        isEmptyState = false
        accessibilityElements = nil
        UIAccessibility.post(notification: .layoutChanged, argument: nil)
    }

    public func showEmptyState() {
        noSelectionLabel.isHidden = false
        contentContainer.isHidden = true
        isEmptyState = true
        UIAccessibility.post(notification: .layoutChanged, argument: noSelectionLabel)
    }

    private func showContentState() {
        noSelectionLabel.isHidden = true
        contentContainer.isHidden = false
    }

    // Helper to clear data when nothing is selected
    public func clearDetails() {
        customerNameValueLabel.text = ""
        customerAddressValueLabel.text = ""
        customerEmailValueLabel.text = ""
        customerPhoneValueLabel.text = ""

        invoiceNumberValueLabel.text = ""
        invoiceDateValueLabel.text = ""
        dueDateValueLabel.text = ""
        statusValueLabel.text = ""

        lineItems = []
        itemsTableView.reloadData()

        subtotalValueLabel.text = ""
        taxValueLabel.text = ""
        totalValueLabel.text = ""

        showEmptyState()
    }

    // MARK: - TableView DataSource & Delegate

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return lineItems.isEmpty ? 1 : lineItems.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if lineItems.isEmpty { return 44 }
        return 40
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: LineItemCell.identifier, for: indexPath) as! LineItemCell
        if lineItems.isEmpty {
            cell.configureForEmpty(emptyLineItemsMessage)
        } else {
            let item = lineItems[indexPath.row]
            cell.configure(with: item, currencyFormatter: currencyFormatter)
            let isOdd = indexPath.row % 2 == 1
            cell.contentView.backgroundColor = isOdd ? UIColor.systemGray6 : UIColor.systemBackground
        }
        cell.selectionStyle = .none
        return cell
    }

    // MARK: - Nested LineItemCell

    class LineItemCell: UITableViewCell {
        static let identifier = "LineItemCell"

        private let descriptionLabel = UILabel()
        private let quantityLabel = UILabel()
        private let unitPriceLabel = UILabel()
        private let lineTotalLabel = UILabel()
        private let emptyLabel = UILabel()

        override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: style, reuseIdentifier: reuseIdentifier)
            setupUI()
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
            setupUI()
        }

        private func setupUI() {
            contentView.clipsToBounds = true
            descriptionLabel.font = UIFont.systemFont(ofSize: 14)
            quantityLabel.font = UIFont.systemFont(ofSize: 14)
            unitPriceLabel.font = UIFont.systemFont(ofSize: 14)
            lineTotalLabel.font = UIFont.systemFont(ofSize: 14)

            descriptionLabel.numberOfLines = 2
            descriptionLabel.textAlignment = .left

            quantityLabel.textAlignment = .center
            unitPriceLabel.textAlignment = .right
            lineTotalLabel.textAlignment = .right

            let stack = UIStackView(arrangedSubviews: [descriptionLabel, quantityLabel, unitPriceLabel, lineTotalLabel])
            stack.axis = .horizontal
            stack.spacing = 8
            stack.alignment = .fill
            stack.distribution = .fill
            stack.translatesAutoresizingMaskIntoConstraints = false

            contentView.addSubview(stack)
            NSLayoutConstraint.activate([
                stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
                stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
                stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
                stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
            ])

            emptyLabel.translatesAutoresizingMaskIntoConstraints = false
            emptyLabel.textAlignment = .center
            emptyLabel.font = UIFont.systemFont(ofSize: 14)
            emptyLabel.textColor = .secondaryLabel
            contentView.addSubview(emptyLabel)
            NSLayoutConstraint.activate([
                emptyLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 6),
                emptyLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -6),
                emptyLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
                emptyLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6)
            ])

            emptyLabel.isHidden = true
        }

        func configure(with item: InvoiceLineItemDto, currencyFormatter: NumberFormatter) {
            emptyLabel.isHidden = true
            descriptionLabel.isHidden = false
            quantityLabel.isHidden = false
            unitPriceLabel.isHidden = false
            lineTotalLabel.isHidden = false

            descriptionLabel.text = item.description
            quantityLabel.text = "\(item.quantity)"
            unitPriceLabel.text = currencyFormatter.string(from: NSNumber(value: item.unitPrice))
            lineTotalLabel.text = currencyFormatter.string(from: NSNumber(value: item.lineTotal))
        }

        func configureForEmpty(_ message: String) {
            emptyLabel.isHidden = false
            descriptionLabel.isHidden = true
            quantityLabel.isHidden = true
            unitPriceLabel.isHidden = true
            lineTotalLabel.isHidden = true
            emptyLabel.text = message
        }
    }
}