package SecondCategoryTableViewCell

import UIKit

public final class SecondCategoryTableViewCell: UITableViewCell {

    public static let reuseIdentifier = "SecondCategoryTableViewCell"

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 1
        label.textColor = .label
        label.setContentHuggingPriority(.defaultLow, for: .horizontal)
        return label
    }()

    private let codeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.textAlignment = .right
        label.numberOfLines = 1
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)
        return label
    }()

    private let masterCategoryLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.adjustsFontForContentSizeCategory = true
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        label.textColor = .label
        return label
    }()

    private let headerStack: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 8
        return stack
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        contentView.addSubview(headerStack)
        headerStack.addArrangedSubview(nameLabel)
        headerStack.addArrangedSubview(codeLabel)

        contentView.addSubview(masterCategoryLabel)
        contentView.addSubview(descriptionLabel)

        NSLayoutConstraint.activate([
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            headerStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            headerStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            masterCategoryLabel.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 6),
            masterCategoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            masterCategoryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            descriptionLabel.topAnchor.constraint(equalTo: masterCategoryLabel.bottomAnchor, constant: 6),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    public func configure(with category: SecondCategory, masterCategoryName: String) {
        nameLabel.text = category.name
        codeLabel.text = category.code
        masterCategoryLabel.text = "Master Category: \(masterCategoryName)"
        descriptionLabel.text = category.description

        accessibilityLabel = "\(category.name), Master Category: \(masterCategoryName), \(category.description)"
        if accessoryType == .disclosureIndicator {
            accessibilityTraits = [.button]
        } else {
            accessibilityTraits = []
        }
    }

    public func setAccessoryVisible(_ visible: Bool) {
        accessoryType = visible ? .disclosureIndicator : .none
        if visible {
            accessibilityTraits = [.button]
        } else {
            accessibilityTraits = []
        }
    }

    public override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        codeLabel.text = nil
        masterCategoryLabel.text = nil
        descriptionLabel.text = nil
        accessibilityLabel = nil
        accessibilityTraits = []
    }
}