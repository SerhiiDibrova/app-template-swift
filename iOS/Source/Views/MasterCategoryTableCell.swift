import UIKit

public struct MasterCategoryUIModel {
    public let name: String
    public let description: String?
    public let isActive: Bool

    public init(name: String, description: String? = nil, isActive: Bool) {
        self.name = name
        self.description = description
        self.isActive = isActive
    }
}

public final class MasterCategoryTableCell: UITableViewCell {

    public static let reuseIdentifier = "MasterCategoryTableCell"

    private let nameLabel = UILabel()
    private let descriptionLabel = UILabel()
    private let activeIndicator = UIView()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupConstraints()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupConstraints()
    }

    private func setupViews() {
        selectionStyle = .none
        contentView.backgroundColor = .systemBackground

        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        nameLabel.textColor = .label
        nameLabel.numberOfLines = 1

        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 2

        activeIndicator.translatesAutoresizingMaskIntoConstraints = false
        activeIndicator.layer.cornerRadius = 6
        activeIndicator.layer.masksToBounds = true
        activeIndicator.backgroundColor = UIColor.systemGray4

        contentView.addSubview(nameLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(activeIndicator)

        contentView.layer.cornerRadius = 8
        contentView.layer.masksToBounds = true
    }

    private func setupConstraints() {
        let padding: CGFloat = 12
        let indicatorSize: CGFloat = 12

        NSLayoutConstraint.activate([
            activeIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            activeIndicator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            activeIndicator.widthAnchor.constraint(equalToConstant: indicatorSize),
            activeIndicator.heightAnchor.constraint(equalToConstant: indicatorSize),

            nameLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: padding),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: padding),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: activeIndicator.leadingAnchor, constant: -8),

            descriptionLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -padding),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -padding)
        ])
    }

    public func configure(with model: MasterCategoryUIModel) {
        nameLabel.text = model.name
        descriptionLabel.text = model.description
        if model.isActive {
            activeIndicator.backgroundColor = UIColor.systemGreen
            activeIndicator.accessibilityLabel = "Active"
        } else {
            activeIndicator.backgroundColor = UIColor.systemGray4
            activeIndicator.accessibilityLabel = "Inactive"
        }
    }

    public override func prepareForReuse() {
        super.prepareForReuse()
        nameLabel.text = nil
        descriptionLabel.text = nil
        activeIndicator.backgroundColor = UIColor.systemGray4
        activeIndicator.accessibilityLabel = nil
    }
}