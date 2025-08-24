import UIKit

public struct ThirdCategoryUIModel {
    public let thirdCategoryName: String
    public let masterCategoryName: String
    public let description: String?
    public let createdDate: Date?

    public init(thirdCategoryName: String,
                masterCategoryName: String,
                description: String? = nil,
                createdDate: Date? = nil) {
        self.thirdCategoryName = thirdCategoryName
        self.masterCategoryName = masterCategoryName
        self.description = description
        self.createdDate = createdDate
    }
}

public final class ThirdCategoryTableViewCell: UITableViewCell {
    public static let reuseIdentifier = "ThirdCategoryTableViewCell"

    public let titleLabel = UILabel()
    public let subtitleLabel = UILabel()
    public let descriptionLabel = UILabel()
    public let createdDateLabel = UILabel()

    private let stackView = UIStackView()

    private static let dateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        df.locale = Locale.current
        return df
    }()

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        setupViews()
        setupConstraints()
        configureAccessibility()
        isAccessibilityElement = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        titleLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        titleLabel.numberOfLines = 1
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        subtitleLabel.numberOfLines = 0
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        descriptionLabel.font = UIFont.preferredFont(forTextStyle: .body)
        descriptionLabel.numberOfLines = 0
        descriptionLabel.adjustsFontForContentSizeCategory = true
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        createdDateLabel.font = UIFont.preferredFont(forTextStyle: .caption1)
        createdDateLabel.numberOfLines = 1
        createdDateLabel.adjustsFontForContentSizeCategory = true
        createdDateLabel.translatesAutoresizingMaskIntoConstraints = false

        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 6
        stackView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stackView)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(subtitleLabel)
        stackView.addArrangedSubview(descriptionLabel)
        stackView.addArrangedSubview(createdDateLabel)

        descriptionLabel.isHidden = true
        createdDateLabel.isHidden = true
    }

    private func setupConstraints() {
        let guide = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: guide.topAnchor),
            stackView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: guide.bottomAnchor)
        ])
    }

    private func configureAccessibility() {
        titleLabel.isAccessibilityElement = true
        subtitleLabel.isAccessibilityElement = true
        descriptionLabel.isAccessibilityElement = true
        createdDateLabel.isAccessibilityElement = true
    }

    private func updateAccessibilityElements() {
        var elements: [UIView] = []
        if !titleLabel.isHidden { elements.append(titleLabel) }
        if !subtitleLabel.isHidden { elements.append(subtitleLabel) }
        if !descriptionLabel.isHidden { elements.append(descriptionLabel) }
        if !createdDateLabel.isHidden { elements.append(createdDateLabel) }

        contentView.accessibilityElements = elements.isEmpty ? nil : elements
    }

    public func configure(with uiModel: ThirdCategoryUIModel) {
        titleLabel.text = uiModel.thirdCategoryName
        subtitleLabel.text = uiModel.masterCategoryName

        if let desc = uiModel.description, !desc.isEmpty {
            descriptionLabel.text = desc
            descriptionLabel.isHidden = false
        } else {
            descriptionLabel.text = nil
            descriptionLabel.isHidden = true
        }

        if let date = uiModel.createdDate {
            createdDateLabel.text = Self.dateFormatter.string(from: date)
            createdDateLabel.isHidden = false
        } else {
            createdDateLabel.text = nil
            createdDateLabel.isHidden = true
        }

        titleLabel.accessibilityLabel = "Third category: \(uiModel.thirdCategoryName)"
        subtitleLabel.accessibilityLabel = "Master category: \(uiModel.masterCategoryName)"
        descriptionLabel.accessibilityLabel = uiModel.description ?? ""
        createdDateLabel.accessibilityLabel = createdDateLabel.text ?? ""

        updateAccessibilityElements()
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
        subtitleLabel.text = nil
        descriptionLabel.text = nil
        createdDateLabel.text = nil
        descriptionLabel.isHidden = true
        createdDateLabel.isHidden = true
        titleLabel.accessibilityLabel = nil
        subtitleLabel.accessibilityLabel = nil
        descriptionLabel.accessibilityLabel = nil
        createdDateLabel.accessibilityLabel = nil
        contentView.accessibilityElements = nil
    }
}