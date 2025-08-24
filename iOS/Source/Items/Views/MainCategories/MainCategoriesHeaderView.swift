import UIKit

public final class MainCategoriesHeaderView: UIView, UISearchBarDelegate {

    public var onSearchTextChanged: ((String) -> Void)?

    public private(set) var kpiViews: [KPIView] = []

    private let searchBar = UISearchBar()
    private let kpiStackView = UIStackView()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    public convenience init() {
        self.init(frame: .zero)
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        // Initialize KPI tiles with default localized titles
        let defaultTitles: [String] = [
            NSLocalizedString("MainCategoriesHeader_KPI_Title_1", comment: "KPI title 1"),
            NSLocalizedString("MainCategoriesHeader_KPI_Title_2", comment: "KPI title 2"),
            NSLocalizedString("MainCategoriesHeader_KPI_Title_3", comment: "KPI title 3")
        ]

        kpiViews = defaultTitles.map { title in
            KPIView(title: title, value: 0)
        }

        kpiStackView.axis = .horizontal
        kpiStackView.alignment = .fill
        kpiStackView.distribution = .fillEqually
        kpiStackView.spacing = 12

        for tile in kpiViews {
            kpiStackView.addArrangedSubview(tile)
        }

        searchBar.delegate = self
        searchBar.placeholder = NSLocalizedString("Search", comment: "")
        searchBar.searchBarStyle = .minimal

        let containerStack = UIStackView(arrangedSubviews: [kpiStackView, searchBar])
        containerStack.axis = .vertical
        containerStack.alignment = .fill
        containerStack.spacing = 12

        addSubview(containerStack)
        containerStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            containerStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            containerStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            containerStack.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            containerStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8)
        ])

        heightAnchor.constraint(greaterThanOrEqualToConstant: 120).isActive = true
    }

    public func configure(kpis: [(title: String, value: Int)], searchPlaceholder: String) {
        for (index, item) in kpis.enumerated() {
            if index < kpiViews.count {
                kpiViews[index].updateTitle(item.title)
                kpiViews[index].updateValue(item.value)
            }
        }
        searchBar.placeholder = searchPlaceholder
    }

    // UISearchBarDelegate
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        onSearchTextChanged?(searchText)
    }
}

public final class KPIView: UIView {

    private let valueLabel = UILabel()
    private let titleLabel = UILabel()

    public init(title: String, value: Int) {
        super.init(frame: .zero)
        setup(title: title, value: value)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup(title: String, value: Int) {
        valueLabel.font = UIFont.preferredFont(forTextStyle: .title2)
        valueLabel.textColor = .label
        valueLabel.textAlignment = .center
        valueLabel.text = "\(value)"

        titleLabel.font = UIFont.preferredFont(forTextStyle: .caption2)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center
        titleLabel.text = title

        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 6

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -8)
        ])
    }

    public func updateValue(_ value: Int) {
        valueLabel.text = "\(value)"
    }

    public func updateTitle(_ title: String) {
        titleLabel.text = title
    }

    public func currentValue() -> Int {
        return Int(valueLabel.text ?? "0") ?? 0
    }

    public func currentTitle() -> String {
        return titleLabel.text ?? ""
    }
}