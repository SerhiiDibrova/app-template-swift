package
import UIKit

final class ItemCell: UITableViewCell {

    // MARK: - UI Components

    private let codeLabel = UILabel()
    private let nameLabel = UILabel()
    private let categoryLabel = UILabel()
    private let priceLabel = UILabel()
    private let stockLabel = UILabel()
    private let reorderLevelLabel = UILabel()
    private let supplierLabel = UILabel()

    private let topStack = UIStackView()
    private let bottomStack = UIStackView()
    private let containerStack = UIStackView()

    // Dynamic brand color that adapts to light/dark mode
    private let brandPurple = UIColor { (traits) -> UIColor in
        if traits.userInterfaceStyle == .dark {
            return UIColor(red: 140.0/255.0, green: 96.0/255.0, blue: 210.0/255.0, alpha: 1.0)
        } else {
            return UIColor(red: 106.0/255.0, green: 13.0/255.0, blue: 173.0/255.0, alpha: 1.0)
        }
    }

    // MARK: - Formatters

    private static let currencyFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.maximumFractionDigits = 2
        nf.locale = Locale.current
        return nf
    }()

    private static let integerFormatter: NumberFormatter = {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.maximumFractionDigits = 0
        nf.locale = Locale.current
        return nf
    }()

    // MARK: - Initializers

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    // MARK: - Setup

    private func commonInit() {
        // Adaptive background
        contentView.backgroundColor = .systemBackground
        backgroundColor = .systemBackground

        // Theme colors
        let primaryTextColor = brandPurple

        // Configure labels
        codeLabel.textColor = primaryTextColor
        nameLabel.textColor = primaryTextColor
        categoryLabel.textColor = primaryTextColor
        priceLabel.textColor = primaryTextColor
        stockLabel.textColor = primaryTextColor
        reorderLevelLabel.textColor = primaryTextColor
        supplierLabel.textColor = primaryTextColor

        // Dynamic type support
        codeLabel.font = UIFont.preferredFont(forTextStyle: .caption2)
        nameLabel.font = UIFont.preferredFont(forTextStyle: .body)
        categoryLabel.font = UIFont.preferredFont(forTextStyle: .caption2)
        priceLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        stockLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        reorderLevelLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        supplierLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)

        codeLabel.adjustsFontForContentSizeCategory = true
        nameLabel.adjustsFontForContentSizeCategory = true
        categoryLabel.adjustsFontForContentSizeCategory = true
        priceLabel.adjustsFontForContentSizeCategory = true
        stockLabel.adjustsFontForContentSizeCategory = true
        reorderLevelLabel.adjustsFontForContentSizeCategory = true
        supplierLabel.adjustsFontForContentSizeCategory = true

        // Layout priorities for a compact, multi-column-like layout
        codeLabel.setContentHuggingPriority(.required, for: .horizontal)
        nameLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        categoryLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        priceLabel.setContentHuggingPriority(.required, for: .horizontal)
        stockLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        reorderLevelLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
        supplierLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        codeLabel.numberOfLines = 1
        nameLabel.numberOfLines = 1
        categoryLabel.numberOfLines = 1
        priceLabel.numberOfLines = 1
        stockLabel.numberOfLines = 1
        reorderLevelLabel.numberOfLines = 1
        supplierLabel.numberOfLines = 1

        // Stacks
        topStack.axis = .horizontal
        topStack.spacing = 8
        topStack.alignment = .fill

        bottomStack.axis = .horizontal
        bottomStack.spacing = 8
        bottomStack.alignment = .fill

        containerStack.axis = .vertical
        containerStack.spacing = 6
        containerStack.alignment = .fill

        // Assemble views
        topStack.addArrangedSubview(codeLabel)
        topStack.addArrangedSubview(nameLabel)
        topStack.addArrangedSubview(categoryLabel)

        bottomStack.addArrangedSubview(priceLabel)
        bottomStack.addArrangedSubview(stockLabel)
        bottomStack.addArrangedSubview(reorderLevelLabel)
        bottomStack.addArrangedSubview(supplierLabel)

        containerStack.addArrangedSubview(topStack)
        containerStack.addArrangedSubview(bottomStack)

        containerStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(containerStack)

        // Constraints
        NSLayoutConstraint.activate([
            containerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            containerStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            containerStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])

        // Selected background
        let selectedBG = UIView()
        selectedBG.backgroundColor = brandPurple.withAlphaComponent(0.15)
        selectedBackgroundView = selectedBG

        // Accessibility
        isAccessibilityElement = false
        codeLabel.isAccessibilityElement = true
        nameLabel.isAccessibilityElement = true
        categoryLabel.isAccessibilityElement = true
        priceLabel.isAccessibilityElement = true
        stockLabel.isAccessibilityElement = true
        reorderLevelLabel.isAccessibilityElement = true
        supplierLabel.isAccessibilityElement = true

        codeLabel.accessibilityTraits = .staticText
        nameLabel.accessibilityTraits = .staticText
        categoryLabel.accessibilityTraits = .staticText
        priceLabel.accessibilityTraits = .staticText
        stockLabel.accessibilityTraits = .staticText
        reorderLevelLabel.accessibilityTraits = .staticText
        supplierLabel.accessibilityTraits = .staticText
    }

    // MARK: - Accessibility

    override var accessibilityElements: [Any]? {
        get {
            return [codeLabel, nameLabel, categoryLabel, priceLabel, stockLabel, reorderLevelLabel, supplierLabel]
        }
        set { /* no-op */ }
    }

    // MARK: - Configuration

    func configure(code: String?, name: String?, category: String?, price: Double?, stock: Int?, reorderLevel: Int?, supplier: String?) {
        codeLabel.text = code ?? ""
        nameLabel.text = name ?? ""
        categoryLabel.text = category ?? ""

        let priceText: String
        if let priceVal = price {
            priceText = ItemCell.currencyFormatter.string(from: NSNumber(value: priceVal)) ?? ""
        } else {
            priceText = ""
        }
        priceLabel.text = priceText

        let stockText: String = {
            if let stockVal = stock {
                return ItemCell.integerFormatter.string(from: NSNumber(value: stockVal)) ?? ""
            }
            return ""
        }()
        stockLabel.text = stockText

        let reorderText: String = {
            if let rr = reorderLevel {
                return ItemCell.integerFormatter.string(from: NSNumber(value: rr)) ?? ""
            }
            return ""
        }()
        reorderLevelLabel.text = reorderText

        supplierLabel.text = supplier ?? ""

        codeLabel.accessibilityLabel = String(format: NSLocalizedString("Code: %@", comment: "Accessibility label for code"), code ?? "")
        nameLabel.accessibilityLabel = String(format: NSLocalizedString("Name: %@", comment: "Accessibility label for name"), name ?? "")
        categoryLabel.accessibilityLabel = String(format: NSLocalizedString("Category: %@", comment: "Accessibility label for category"), category ?? "")
        priceLabel.accessibilityLabel = String(format: NSLocalizedString("Price: %@", comment: "Accessibility label for price"), priceText)
        stockLabel.accessibilityLabel = String(format: NSLocalizedString("Stock: %@", comment: "Accessibility label for stock"), stockText)
        reorderLevelLabel.accessibilityLabel = String(format: NSLocalizedString("Reorder level: %@", comment: "Accessibility label for reorder level"), reorderText)
        supplierLabel.accessibilityLabel = String(format: NSLocalizedString("Supplier: %@", comment: "Accessibility label for supplier"), supplier ?? "")
    }

    // MARK: - Reuse

    override func prepareForReuse() {
        super.prepareForReuse()
        codeLabel.text = ""
        nameLabel.text = ""
        categoryLabel.text = ""
        priceLabel.text = ""
        stockLabel.text = ""
        reorderLevelLabel.text = ""
        supplierLabel.text = ""

        codeLabel.accessibilityLabel = nil
        nameLabel.accessibilityLabel = nil
        categoryLabel.accessibilityLabel = nil
        priceLabel.accessibilityLabel = nil
        stockLabel.accessibilityLabel = nil
        reorderLevelLabel.accessibilityLabel = nil
        supplierLabel.accessibilityLabel = nil
    }
}