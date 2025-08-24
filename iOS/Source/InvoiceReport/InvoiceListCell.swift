import UIKit

public protocol InvoiceDisplayable {
    var invoiceNo: String? { get }
    var customerName: String? { get }
    var invoiceDate: Date? { get }
    var dueDate: Date? { get }
    var subTotal: Double? { get }
    var tax: Double? { get }
    var total: Double? { get }
    var status: String? { get }
}

final class InvoiceListCell: UITableViewCell {

    static let identifier = "InvoiceListCell"

    private let stackView = UIStackView()
    private let invoiceNoLabel = UILabel()
    private let customerLabel = UILabel()
    private let invoiceDateLabel = UILabel()
    private let dueDateLabel = UILabel()
    private let subTotalLabel = UILabel()
    private let taxLabel = UILabel()
    private let totalLabel = UILabel()
    private let statusLabel = UILabel()

    // Zebra striping support
    var isEvenRow: Bool = true {
        didSet {
            contentView.backgroundColor = isEvenRow ? UIColor.white : UIColor(white: 0.95, alpha: 1.0)
        }
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        let labels = [invoiceNoLabel, customerLabel, invoiceDateLabel, dueDateLabel, subTotalLabel, taxLabel, totalLabel, statusLabel]

        // Styling
        labels.forEach { lbl in
            lbl.font = UIFont.systemFont(ofSize: 12)
            lbl.textColor = UIColor.label
            lbl.textAlignment = .left
            lbl.numberOfLines = 1
            lbl.adjustsFontSizeToFitWidth = true
            lbl.minimumScaleFactor = 0.7
            lbl.isAccessibilityElement = true
            lbl.accessibilityTraits = .staticText
        }

        // Stack view configuration for a multi-column grid feel
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        stackView.addArrangedSubview(invoiceNoLabel)
        stackView.addArrangedSubview(customerLabel)
        stackView.addArrangedSubview(invoiceDateLabel)
        stackView.addArrangedSubview(dueDateLabel)
        stackView.addArrangedSubview(subTotalLabel)
        stackView.addArrangedSubview(taxLabel)
        stackView.addArrangedSubview(totalLabel)
        stackView.addArrangedSubview(statusLabel)

        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4)
        ])

        // Accessibility focus order
        accessibilityElements = labels

        // Default appearance
        contentView.backgroundColor = UIColor.white
        backgroundColor = UIColor.white
        isEvenRow = true
        self.selectionStyle = .none
    }

    func configure(with invoice: InvoiceDisplayable) {
        let no = invoice.invoiceNo ?? "--"
        invoiceNoLabel.text = no

        let customer = invoice.customerName ?? "--"
        customerLabel.text = customer

        let invDate = invoice.invoiceDate
        invoiceDateLabel.text = formatDate(invDate) ?? "--"

        let due = invoice.dueDate
        dueDateLabel.text = formatDate(due) ?? "--"

        let sub = invoice.subTotal
        subTotalLabel.text = formatCurrency(sub) ?? "--"

        let tax = invoice.tax
        taxLabel.text = formatCurrency(tax) ?? "--"

        let tot = invoice.total
        totalLabel.text = formatCurrency(tot) ?? "--"

        let status = invoice.status ?? "--"
        statusLabel.text = status

        // Accessibility values for each field
        invoiceNoLabel.accessibilityValue = invoiceNoLabel.text
        customerLabel.accessibilityValue = customerLabel.text
        invoiceDateLabel.accessibilityValue = invoiceDateLabel.text
        dueDateLabel.accessibilityValue = dueDateLabel.text
        subTotalLabel.accessibilityValue = subTotalLabel.text
        taxLabel.accessibilityValue = taxLabel.text
        totalLabel.accessibilityValue = totalLabel.text
        statusLabel.accessibilityValue = statusLabel.text

        // Screen reader description for the row
        let desc = "Invoice \(invoiceNoLabel.text ?? "--"), Customer \(customerLabel.text ?? "--"), Status \(statusLabel.text ?? "--")"
        self.accessibilityLabel = desc
        self.isAccessibilityElement = false
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        [invoiceNoLabel, customerLabel, invoiceDateLabel, dueDateLabel, subTotalLabel, taxLabel, totalLabel, statusLabel].forEach { $0.text = nil }
        invoiceNoLabel.text = "--"
        customerLabel.text = "--"
        invoiceDateLabel.text = "--"
        dueDateLabel.text = "--"
        subTotalLabel.text = "--"
        taxLabel.text = "--"
        totalLabel.text = "--"
        statusLabel.text = "--"
        // Reset accessibility values
        [invoiceNoLabel, customerLabel, invoiceDateLabel, dueDateLabel, subTotalLabel, taxLabel, totalLabel, statusLabel].forEach { $0.accessibilityValue = $0.text }
        self.accessibilityLabel = nil
    }

    // MARK: - Data formatting helpers

    private func formatDate(_ date: Date?) -> String? {
        guard let d = date else { return nil }
        return SharedFormatters.dateFormatter.string(from: d)
    }

    private func formatCurrency(_ value: Double?) -> String? {
        guard let v = value else { return nil }
        return SharedFormatters.currencyFormatter.string(from: NSNumber(value: v))
    }

    // MARK: - Shared formatters (locale-aware)

    private struct SharedFormatters {
        static let dateFormatter: DateFormatter = {
            let df = DateFormatter()
            df.dateStyle = .short
            df.timeStyle = .none
            df.locale = Locale.current
            return df
        }()

        static let currencyFormatter: NumberFormatter = {
            let nf = NumberFormatter()
            nf.numberStyle = .currency
            nf.locale = Locale.current
            return nf
        }()
    }
}