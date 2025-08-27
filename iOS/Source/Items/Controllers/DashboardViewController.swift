import UIKit

class DashboardViewController: UIViewController {

    private var data: [String: Any]?

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let bodyStackView = UIStackView()
    private var cards: [UIView] = []
    private var cardLabels: [UILabel] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.accessibilityIdentifier = "DashboardRootView"
        setupUI()
        setupConstraints()
        configureLocalization()
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.preferredFont(forTextStyle: .largeTitle)
        titleLabel.textAlignment = .left
        titleLabel.numberOfLines = 0
        titleLabel.accessibilityIdentifier = "DashboardTitle"
        titleLabel.accessibilityTraits = .header
        contentView.addSubview(titleLabel)

        bodyStackView.translatesAutoresizingMaskIntoConstraints = false
        bodyStackView.axis = .vertical
        bodyStackView.spacing = 12
        bodyStackView.alignment = .fill
        bodyStackView.distribution = .fill
        contentView.addSubview(bodyStackView)

        for i in 0..<3 {
            let card = makeCardView(index: i)
            bodyStackView.addArrangedSubview(card)
            cards.append(card)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            bodyStackView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            bodyStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            bodyStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            bodyStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
    }

    private func makeCardView(index: Int) -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.layer.cornerRadius = 12
        card.layer.masksToBounds = true
        card.backgroundColor = UIColor.secondarySystemBackground

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        label.textAlignment = .center
        let title = String(format: NSLocalizedString("Card %d Placeholder", comment: "Card placeholder title"), index + 1)
        label.text = title
        label.textColor = UIColor.label
        label.font = UIFont.preferredFont(forTextStyle: .title3)
        card.addSubview(label)

        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: card.leadingAnchor, constant: 8),
            label.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -8)
        ])

        card.isAccessibilityElement = true
        card.accessibilityIdentifier = "DashboardCard\(index + 1)"
        card.accessibilityLabel = String(format: NSLocalizedString("Card %d", comment: "Card accessibility label"), index + 1)
        card.accessibilityTraits = .button

        let heightConstraint = card.heightAnchor.constraint(equalToConstant: 150)
        heightConstraint.isActive = true

        cardLabels.append(label)

        return card
    }

    private func configureLocalization() {
        titleLabel.text = NSLocalizedString("Dashboard", comment: "Dashboard title")
    }

    func configure(with data: [String: Any]?) {
        self.data = data
        if let data = data,
           let titles = data["cardTitles"] as? [String], titles.count >= 3 {
            for (idx, title) in titles.enumerated() {
                if idx < cardLabels.count {
                    cardLabels[idx].text = title
                }
            }
        }
    }

    deinit {
    }
}