import UIKit

struct BrandUIModel: Equatable {
    let id: String
    let code: String
    let name: String
    let description: String?
}

final class Observable<T> {
    var value: T {
        didSet { observer?(value) }
    }
    private var observer: ((T) -> Void)?
    init(_ value: T) {
        self.value = value
    }
    func bind(_ listener: @escaping (T) -> Void) {
        self.observer = listener
        listener(value)
    }
}

final class BrandListViewModel {
    private var allBrands: [BrandUIModel] = []
    let brands: Observable<[BrandUIModel]> = Observable([])

    var searchQuery: String = "" {
        didSet { filterBrands() }
    }

    init(brands: [BrandUIModel] = []) {
        self.allBrands = brands
        filterBrands()
    }

    func load(brands: [BrandUIModel]) {
        self.allBrands = brands
        filterBrands()
    }

    private func filterBrands() {
        let query = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if query.isEmpty {
            brands.value = allBrands
        } else {
            brands.value = allBrands.filter { brand in
                brand.code.lowercased().contains(query) || brand.name.lowercased().contains(query)
            }
        }
    }
}

final class BrandTableViewCell: UITableViewCell {
    private let stackView = UIStackView()
    private let nameLabel = UILabel()
    private let codeLabel = UILabel()
    private let descriptionLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
    }

    private func setupViews() {
        selectionStyle = .default
        nameLabel.font = UIFont.preferredFont(forTextStyle: .headline)
        nameLabel.numberOfLines = 0
        codeLabel.font = UIFont.preferredFont(forTextStyle: .subheadline)
        codeLabel.textColor = .secondaryLabel
        codeLabel.numberOfLines = 0
        descriptionLabel.font = UIFont.preferredFont(forTextStyle: .body)
        descriptionLabel.textColor = .secondaryLabel
        descriptionLabel.numberOfLines = 0

        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 6
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.addArrangedSubview(nameLabel)
        stackView.addArrangedSubview(codeLabel)
        stackView.addArrangedSubview(descriptionLabel)

        contentView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }

    func configure(with brand: BrandUIModel) {
        nameLabel.text = brand.name
        codeLabel.text = "\(brand.code)"
        descriptionLabel.text = brand.description ?? ""
        isAccessibilityElement = true
        accessibilityLabel = "\(brand.name), \(brand.code)"
        accessibilityHint = descriptionLabel.text
    }
}

protocol BrandListViewControllerDelegate: AnyObject {
    func brandListViewController(_ controller: BrandListViewController, didSelectBrand brand: BrandUIModel)
    func brandListViewController(_ controller: BrandListViewController, didRequestEditBrand brand: BrandUIModel)
}

final class BrandListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    weak var delegate: BrandListViewControllerDelegate?

    private let searchBar = UISearchBar()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let viewModel: BrandListViewModel

    private var currentBrands: [BrandUIModel] = []

    init(viewModel: BrandListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("Brands", comment: "Brand list title")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupSearchBar()
        setupTableView()
        bindViewModel()
        setupDoubleTapEditing()
        if currentBrands.isEmpty {
            // Optional: Localized placeholder or empty state handling can be added here.
        }
    }

    private func setupSearchBar() {
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = NSLocalizedString("Search by code or name", comment: "Brand search placeholder")
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        view.addSubview(searchBar)

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(BrandTableViewCell.self, forCellReuseIdentifier: "BrandCell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.estimatedRowHeight = 100
        tableView.rowHeight = UITableView.automaticDimension
        tableView.accessibilityLabel = NSLocalizedString("Brand list", comment: "Brand list accessibility label")
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func bindViewModel() {
        viewModel.brands.bind { [weak self] brands in
            self?.currentBrands = brands
            self?.tableView.reloadData()
        }
    }

    private func setupDoubleTapEditing() {
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleTableDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        doubleTap.cancelsTouchesInView = false
        tableView.addGestureRecognizer(doubleTap)
    }

    @objc private func handleTableDoubleTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: tableView)
        if let indexPath = tableView.indexPathForRow(at: point) {
            let brand = currentBrands[indexPath.row]
            delegate?.brandListViewController(self, didRequestEditBrand: brand)
        }
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return currentBrands.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "BrandCell", for: indexPath) as? BrandTableViewCell else {
            return UITableViewCell()
        }
        let brand = currentBrands[indexPath.row]
        cell.configure(with: brand)
        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let brand = currentBrands[indexPath.row]
        delegate?.brandListViewController(self, didSelectBrand: brand)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchQuery = searchText
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}