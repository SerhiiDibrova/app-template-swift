// package KPIView

import UIKit

// MARK: - Data Model

struct InvoiceKPIData {
    // Core values
    let totalInvoices: Int?
    let totalAmount: Double?
    let averageInvoice: Double?
    
    // Optional deltas for trend indicators
    let deltaInvoices: Int?
    let deltaAmount: Double?
    let deltaAverage: Double?
    
    init(totalInvoices: Int? = nil,
         totalAmount: Double? = nil,
         averageInvoice: Double? = nil,
         deltaInvoices: Int? = nil,
         deltaAmount: Double? = nil,
         deltaAverage: Double? = nil) {
        self.totalInvoices = totalInvoices
        self.totalAmount = totalAmount
        self.averageInvoice = averageInvoice
        self.deltaInvoices = deltaInvoices
        self.deltaAmount = deltaAmount
        self.deltaAverage = deltaAverage
    }
}

// MARK: - Formatter Utilities

final class FormatterUtil {
    static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        return nf
    }()
    
    static let decimalFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = Locale.current
        nf.maximumFractionDigits = 2
        nf.minimumFractionDigits = 2
        return nf
    }()
    
    static let integerFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = Locale.current
        nf.maximumFractionDigits = 0
        nf.minimumFractionDigits = 0
        return nf
    }()
    
    static func formatCurrency(_ value: Double?) -> String? {
        guard let v = value else { return nil }
        return currencyFormatter.string(from: NSNumber(value: v))
    }
    
    static func formatNumber(_ value: Int?) -> String? {
        guard let v = value else { return nil }
        return integerFormatter.string(from: NSNumber(value: v))
    }
    
    static func formatAmount(_ value: Double?) -> String? {
        guard let v = value else { return nil }
        // Use two decimals for monetary values where appropriate
        return decimalFormatter.string(from: NSNumber(value: v))
    }
}

// MARK: - KPI Card View

final class KPICardView: UIView {
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let deltaLabel = UILabel()
    
    private let containerStack = UIStackView()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        applyStyling()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        applyStyling()
    }
    
    private func setupViews() {
        // Title
        titleLabel.font = UIFont.preferredFont(forTextStyle: .caption2)
        titleLabel.textColor = UIColor.secondaryLabel
        titleLabel.numberOfLines = 1
        // Value
        valueLabel.font = UIFont.preferredFont(forTextStyle: .title2)
        valueLabel.textColor = UIColor.label
        valueLabel.numberOfLines = 1
        // Delta
        deltaLabel.font = UIFont.preferredFont(forTextStyle: .caption2)
        deltaLabel.numberOfLines = 1
        deltaLabel.textAlignment = .right
        
        // Stack
        containerStack.axis = .vertical
        containerStack.alignment = .fill
        containerStack.spacing = 6
        containerStack.translatesAutoresizingMaskIntoConstraints = false
        containerStack.addArrangedSubview(titleLabel)
        containerStack.addArrangedSubview(valueLabel)
        containerStack.addArrangedSubview(deltaLabel)
        
        addSubview(containerStack)
        
        // Constraints
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            containerStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])
        
        // Accessibility
        isAccessibilityElement = true
        accessibilityTraits = .staticText
    }
    
    private func applyStyling() {
        // Card appearance
        layer.cornerRadius = 12
        layer.masksToBounds = false
        layer.borderColor = UIColor.systemGray4.cgColor
        layer.borderWidth = 1
        
        // Subtle elevation
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowRadius = 6
        layer.shadowOffset = CGSize(width: 0, height: 2)
        backgroundColor = UIColor.systemBackground
    }
    
    // Public update
    func update(title: String, value: String, deltaText: String?, showDelta: Bool) {
        titleLabel.text = title
        valueLabel.text = value
        
        if showDelta, let delta = deltaText {
            deltaLabel.isHidden = false
            deltaLabel.text = delta
            deltaLabel.textColor = delta.hasPrefix("▲") ? UIColor.systemGreen : UIColor.systemRed
            deltaLabel.accessibilityLabel = delta
        } else {
            deltaLabel.isHidden = true
            deltaLabel.text = nil
            deltaLabel.accessibilityLabel = nil
        }
        
        // Accessibility summary
        var acc = "\(title). \(value)."
        if showDelta, let delta = deltaText {
            acc += " \(delta)."
        }
        accessibilityLabel = acc
    }
}

// MARK: - KPI View (Container)

final class KPIView: UIView {
    private let invoicesCard = KPICardView()
    private let totalAmountCard = KPICardView()
    private let averageCard = KPICardView()
    
    private let stackView = UIStackView()
    
    init() {
        super.init(frame: .zero)
        setupViews()
        layoutCards()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        layoutCards()
    }
    
    private func setupViews() {
        translatesAutoresizingMaskIntoConstraints = false
        
        // Stack setup for equal width cards
        stackView.axis = .horizontal
        stackView.alignment = .fill
        stackView.distribution = .fillEqually
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        // Prepare cards
        invoicesCard.translatesAutoresizingMaskIntoConstraints = false
        totalAmountCard.translatesAutoresizingMaskIntoConstraints = false
        averageCard.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(stackView)
        stackView.addArrangedSubview(invoicesCard)
        stackView.addArrangedSubview(totalAmountCard)
        stackView.addArrangedSubview(averageCard)
        
        // Constraints for stack
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])
        
        // Accessibility container
        isAccessibilityElement = false
        accessibilityElements = [invoicesCard, totalAmountCard, averageCard]
    }
    
    private func layoutCards() {
        // No additional layout required; UIStackView handles equal widths with .fillEqually
    }
    
    // MARK: - Public API
    
    func update(with data: InvoiceKPIData) {
        // Localized titles
        let titleInvoices = NSLocalizedString("Total Invoices", comment: "KPI Title for total invoices")
        let titleAmount = NSLocalizedString("Total Amount", comment: "KPI Title for total amount")
        let titleAverage = NSLocalizedString("Average Invoice", comment: "KPI Title for average invoice")
        
        // Values with formatting
        let invoicesValue = FormatterUtil.formatNumber(data.totalInvoices) ?? "—"
        let amountValue = FormatterUtil.formatCurrency(data.totalAmount) ?? "—"
        let averageValue = FormatterUtil.formatAmount(data.averageInvoice) ?? "—"
        
        // Deltas
        var invoicesDeltaText: String? = nil
        if let d = data.deltaInvoices, d != 0 {
            let sign = d > 0 ? "▲" : "▼"
            if let formatted = FormatterUtil.formatNumber(abs(d)) {
                invoicesDeltaText = "\(sign) \(formatted)"
            } else {
                invoicesDeltaText = "\(sign) \(abs(d))"
            }
        }
        
        var amountDeltaText: String? = nil
        if let d = data.deltaAmount, d != 0 {
            let sign = d > 0 ? "▲" : "▼"
            if let formatted = FormatterUtil.formatCurrency(abs(d)) {
                amountDeltaText = "\(sign) \(formatted)"
            } else {
                amountDeltaText = "\(sign) \(abs(d))"
            }
        }
        
        var averageDeltaText: String? = nil
        if let d = data.deltaAverage, d != 0 {
            let sign = d > 0 ? "▲" : "▼"
            if let formatted = FormatterUtil.formatAmount(abs(d)) {
                averageDeltaText = "\(sign) \(formatted)"
            } else {
                averageDeltaText = "\(sign) \(abs(d))"
            }
        }
        
        // Update cards
        invoicesCard.update(title: titleInvoices, value: invoicesValue, deltaText: invoicesDeltaText, showDelta: invoicesDeltaText != nil)
        totalAmountCard.update(title: titleAmount, value: amountValue, deltaText: amountDeltaText, showDelta: amountDeltaText != nil)
        averageCard.update(title: titleAverage, value: averageValue, deltaText: averageDeltaText, showDelta: averageDeltaText != nil)
    }
}