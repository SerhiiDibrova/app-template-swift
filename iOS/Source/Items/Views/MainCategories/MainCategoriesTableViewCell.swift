import UIKit

final class MainCategoriesTableViewCell: UITableViewCell {

    static let reuseIdentifier = "MainCategoriesTableViewCell"

    private let activeIndicatorView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 6
        view.clipsToBounds = true
        return view
    }()

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.textColor = .label
        label.numberOfLines = 1
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let codeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let descriptionPreviewLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .subheadline)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let dateHintLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.preferredFont(forTextStyle: .footnote)
        label.textColor = .secondaryLabel
        label.numberOfLines = 1
        label.adjustsFontForContentSizeCategory = true
        return label
    }()

    private let textStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .leading
        stack.spacing = 4
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    private let mainStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        contentView.addSubview(mainStack)

        textStack.addArrangedSubview(nameLabel)
        textStack.addArrangedSubview(codeLabel)
        textStack.addArrangedSubview(descriptionPreviewLabel)
        textStack.addArrangedSubview(dateHintLabel)

        mainStack.addArrangedSubview(activeIndicatorView)
        mainStack.addArrangedSubview(textStack)

        NSLayoutConstraint.activate([
            activeIndicatorView.widthAnchor.constraint(equalToConstant: 12),
            activeIndicatorView.heightAnchor.constraint(equalToConstant: 12),

            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])

        selectionStyle = .none
        dateHintLabel.isHidden = true
    }

    func configure(with model: MainCategoryUIModel) {
        nameLabel.text = model.name
        codeLabel.text = model.code
        descriptionPreviewLabel.text = model.descriptionPreview

        if let date = model.dateHint, !date.isEmpty {
            dateHintLabel.text = date
            dateHintLabel.isHidden = false
        } else {
            dateHintLabel.text = nil
            dateHintLabel.isHidden = true
        }

        activeIndicatorView.backgroundColor = model.isActive ? UIColor.systemGreen : UIColor.systemGray3

        self.isAccessibilityElement = true
        let dateText = model.dateHint ?? "No date"
        self.accessibilityLabel = "Name: \(model.name). Code: \(model.code). Description: \(model.descriptionPreview). Date: \(dateText). Status: \(model.isActive ? "Active" : "Inactive")"
        self.accessibilityHint = nil
        self.accessibilityTraits = .staticText
    }

    func setAlternateStyle(_ isAlternate: Bool) {
        contentView.backgroundColor = isAlternate ? UIColor.secondarySystemGroupedBackground : UIColor.systemBackground
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        codeLabel.text = nil
        descriptionPreviewLabel.text = nil
        dateHintLabel.text = nil
        dateHintLabel.isHidden = true
        activeIndicatorView.backgroundColor = UIColor.systemGray3
        self.isAccessibilityElement = false
        self.accessibilityLabel = nil
        self.accessibilityTraits = []
    }
}