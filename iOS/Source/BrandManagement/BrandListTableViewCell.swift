import UIKit

final class BrandListTableViewCell: UITableViewCell {

    static let reuseIdentifier = "BrandListTableViewCell"

    private let codeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        label.textColor = .label
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        label.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        label.textColor = .label
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let statusIndicator: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 6
        view.clipsToBounds = true
        return view
    }()

    private let textStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    // MARK: - Init

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureUI()
    }

    // MARK: - Configuration

    func configure(with model: BrandUIModel) {
        codeLabel.text = model.code
        nameLabel.text = model.name
        descriptionLabel.text = model.description
        statusIndicator.backgroundColor = model.isActive ? UIColor.systemGreen : UIColor.systemGray4

        // Accessibility
        codeLabel.accessibilityIdentifier = "brandCodeLabel"
        codeLabel.accessibilityLabel = "Brand code \(model.code)"

        nameLabel.accessibilityIdentifier = "brandNameLabel"
        nameLabel.accessibilityLabel = "Brand name \(model.name)"

        descriptionLabel.accessibilityIdentifier = "brandDescriptionLabel"
        descriptionLabel.accessibilityLabel = model.description

        statusIndicator.isAccessibilityElement = true
        statusIndicator.accessibilityIdentifier = "brandStatusIndicator"
        statusIndicator.accessibilityLabel = model.isActive ? "Active" : "Inactive"
    }

    // MARK: - Private

    private func configureUI() {
        selectionStyle = .none

        contentView.addSubview(textStack)
        contentView.addSubview(statusIndicator)

        textStack.addArrangedSubview(codeLabel)
        textStack.addArrangedSubview(nameLabel)
        textStack.addArrangedSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            textStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            textStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            statusIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            statusIndicator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            statusIndicator.widthAnchor.constraint(equalToConstant: 12),
            statusIndicator.heightAnchor.constraint(equalToConstant: 12),

            textStack.trailingAnchor.constraint(lessThanOrEqualTo: statusIndicator.leadingAnchor, constant: -8)
        ])
    }
}