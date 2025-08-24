// Package KPIBlockView

import UIKit

public struct DashboardMetricsViewModel {
    public let title: String
    public let value: String
    public let currencySuffix: String?
    public let unit: String?
    public let deltaPercent: Double?
    public let accessibilityHint: String?
    
    public init(title: String,
                value: String,
                currencySuffix: String? = nil,
                unit: String? = nil,
                deltaPercent: Double? = nil,
                accessibilityHint: String? = nil) {
        self.title = title
        self.value = value
        self.currencySuffix = currencySuffix
        self.unit = unit
        self.deltaPercent = deltaPercent
        self.accessibilityHint = accessibilityHint
    }
}

public final class KPIBlockView: UIView {
    
    // MARK: - Subviews
    
    private let containerView = UIView()
    
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let currencySuffixLabel = UILabel()
    private let unitLabel = UILabel()
    
    private let deltaStack = UIStackView()
    private let deltaArrowImageView = UIImageView()
    private let deltaLabel = UILabel()
    
    // MARK: - Layout constants
    
    private let tileHeight: CGFloat = 120.0
    private let contentPadding: CGFloat = 12.0
    private let verticalSpacing: CGFloat = 6.0
    
    // MARK: - Theming
    
    private var brandBlue: UIColor {
        return UIColor(named: "BrandBlue") ?? UIColor.systemBlue
    }
    private var neutralGray: UIColor {
        return UIColor.secondaryLabel
    }
    private var positiveDeltaColor: UIColor {
        return UIColor.systemGreen
    }
    private var negativeDeltaColor: UIColor {
        return UIColor.systemRed
    }
    
    // MARK: - Init
    
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupConstraints()
        applyDefaultAppearance()
        isAccessibilityElement = false
        accessibilityTraits = .none
        heightAnchor.constraint(equalToConstant: tileHeight).isActive = true
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupConstraints()
        applyDefaultAppearance()
        isAccessibilityElement = false
        accessibilityTraits = .none
        heightAnchor.constraint(equalToConstant: tileHeight).isActive = true
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        // Container
        addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.layer.cornerRadius = 10
        containerView.layer.masksToBounds = true
        containerView.backgroundColor = UIColor.systemBackground
        
        // Title
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        titleLabel.textColor = neutralGray
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.8
        titleLabel.isAccessibilityElement = true
        titleLabel.accessibilityIdentifier = "kpi_title"
        
        // Value + currency suffix
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        valueLabel.textColor = brandBlue
        valueLabel.textAlignment = .center
        valueLabel.numberOfLines = 1
        valueLabel.adjustsFontSizeToFitWidth = true
        valueLabel.minimumScaleFactor = 0.8
        valueLabel.isAccessibilityElement = true
        valueLabel.accessibilityIdentifier = "kpi_value"
        
        currencySuffixLabel.translatesAutoresizingMaskIntoConstraints = false
        currencySuffixLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        currencySuffixLabel.textColor = neutralGray
        currencySuffixLabel.textAlignment = .left
        currencySuffixLabel.isAccessibilityElement = false
        
        let valueStack = UIStackView(arrangedSubviews: [valueLabel, currencySuffixLabel])
        valueStack.axis = .horizontal
        valueStack.spacing = 6
        valueStack.alignment = .center
        valueStack.translatesAutoresizingMaskIntoConstraints = false
        
        // Unit
        unitLabel.translatesAutoresizingMaskIntoConstraints = false
        unitLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        unitLabel.textColor = neutralGray
        unitLabel.textAlignment = .center
        unitLabel.isAccessibilityElement = false
        
        // Delta
        deltaStack.axis = .horizontal
        deltaStack.alignment = .center
        deltaStack.spacing = 6
        deltaStack.translatesAutoresizingMaskIntoConstraints = false
        
        deltaArrowImageView.translatesAutoresizingMaskIntoConstraints = false
        deltaArrowImageView.contentMode = .scaleAspectFit
        deltaArrowImageView.setContentHuggingPriority(.required, for: .horizontal)
        deltaArrowImageView.setContentCompressionResistancePriority(.required, for: .horizontal)
        deltaArrowImageView.tintColor = positiveDeltaColor
        
        deltaLabel.translatesAutoresizingMaskIntoConstraints = false
        deltaLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        deltaLabel.textColor = positiveDeltaColor
        deltaLabel.isAccessibilityElement = true
        deltaLabel.accessibilityIdentifier = "kpi_delta"
        
        deltaStack.addArrangedSubview(deltaArrowImageView)
        deltaStack.addArrangedSubview(deltaLabel)
        
        // Main stack
        let contentStack = UIStackView(arrangedSubviews: [titleLabel, valueStack, unitLabel, deltaStack])
        contentStack.axis = .vertical
        contentStack.alignment = .center
        contentStack.spacing = verticalSpacing
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(contentStack)
        contentStack.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: contentPadding).isActive = true
        contentStack.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -contentPadding).isActive = true
        contentStack.topAnchor.constraint(equalTo: containerView.topAnchor, constant: contentPadding).isActive = true
        contentStack.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -contentPadding).isActive = true
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            containerView.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6)
        ])
    }
    
    private func applyDefaultAppearance() {
        backgroundColor = UIColor.clear
        // Subtle shadow for tile emphasis (optional)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 4
        layer.masksToBounds = false
    }
    
    // MARK: - Public API
    
    public func configure(with model: DashboardMetricsViewModel) {
        // Localize title
        titleLabel.text = NSLocalizedString(model.title, comment: "")
        // Value + currency suffix
        valueLabel.text = model.value
        currencySuffixLabel.text = model.currencySuffix ?? ""
        // Unit
        unitLabel.text = model.unit ?? ""
        
        // Delta
        if let delta = model.deltaPercent {
            deltaStack.isHidden = false
            let isPositive = delta >= 0
            let sign = isPositive ? "+" : "-"
            let absDelta = abs(delta)
            // Format with one decimal
            deltaLabel.text = String(format: "%@%.1f%%", sign, absDelta)
            let color = isPositive ? positiveDeltaColor : negativeDeltaColor
            deltaLabel.textColor = color
            deltaArrowImageView.tintColor = color
            let imageName = isPositive ? "arrow.up" : "arrow.down"
            deltaArrowImageView.image = UIImage(systemName: imageName)
            deltaArrowImageView.isHidden = false
            deltaLabel.isHidden = false
            // Accessibility
            deltaLabel.accessibilityLabel = String(format: NSLocalizedString("Delta: %@%.1f percent", comment: ""), sign, absDelta)
        } else {
            deltaStack.isHidden = true
        }
        
        // Accessibility hints
        if let hint = model.accessibilityHint {
            accessibilityHint = hint
        } else {
            accessibilityHint = nil
        }
        // Overall accessibility
        let accTitle = titleLabel.text ?? ""
        let accValue = valueLabel.text ?? ""
        self.accessibilityLabel = accTitle + " " + accValue
    }
}