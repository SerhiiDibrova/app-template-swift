import UIKit

protocol ProductListControllerDelegate: AnyObject {
    func didSelectProduct(_ product: Product)
    func addNewProduct()
}

class ItemCell: UITableViewCell {
    private let codeLabel = UILabel()
    private let nameLabel = UILabel()
    private let categoryLabel = UILabel()
    private let priceLabel = UILabel()
    private let stockLabel = UILabel()
    private let reorderLabel = UILabel()
    private let supplierLabel = UILabel()
    private let topStack = UIStackView()
    private let middleStack = UIStackView()
    private let bottomStack = UIStackView()
    private let mainStack = UIStackView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        codeLabel.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        categoryLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        priceLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        stockLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        reorderLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        supplierLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)

        topStack.axis = .horizontal
        topStack.spacing = 8
        topStack.alignment = .fill
        topStack.distribution = .fill

        middleStack.axis = .horizontal
        middleStack.spacing = 12
        middleStack.alignment = .fill
        middleStack.distribution = .fill

        bottomStack.axis = .horizontal
        bottomStack.spacing = 12
        bottomStack.alignment = .fill
        bottomStack.distribution = .fill

        topStack.addArrangedSubview(codeLabel)
        topStack.addArrangedSubview(nameLabel)

        middleStack.addArrangedSubview(categoryLabel)
        middleStack.addArrangedSubview(priceLabel)

        bottomStack.addArrangedSubview(stockLabel)
        bottomStack.addArrangedSubview(reorderLabel)
        bottomStack.addArrangedSubview(supplierLabel)

        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.alignment = .fill
        mainStack.distribution = .fill

        mainStack.addArrangedSubview(topStack)
        mainStack.addArrangedSubview(middleStack)
        mainStack.addArrangedSubview(bottomStack)

        contentView.addSubview(mainStack)
        mainStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            mainStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            mainStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            mainStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
        contentView.layer.borderWidth = 0.5
        contentView.layer.borderColor = UIColor.separator.cgColor
        contentView.layer.cornerRadius = 8
        selectionStyle = .blue
    }

    func configure(with product: Product) {
        codeLabel.text = product.code
        nameLabel.text = product.name
        categoryLabel.text = product.category
        if let price = product.price as Double? {
            priceLabel.text = String(format: "$%.2f", price)
        } else {
            priceLabel.text = "-"
        }
        stockLabel.text = "Stock: \(product.stock)"
        reorderLabel.text = "Reorder: \(product.reorderLevel)"
        supplierLabel.text = product.supplier
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        contentView.backgroundColor = selected ? UIColor.systemPurple.withAlphaComponent(0.15) : .white
        layer.borderWidth = selected ? 1.0 : 0.0
        layer.borderColor = selected ? UIColor.systemPurple.cgColor : UIColor.clear.cgColor
    }
}

class ProductListController: UIViewController {

    weak var delegate: ProductListControllerDelegate?

    // UI Components
    private let headerView = UIView()
    private let headerLabel = UILabel()
    private let searchBar = UISearchBar()
    private let categoryPicker = UIPickerView()
    private let tableView = UITableView()

    // Data
    private var allProducts: [Product] = []
    private var filteredProducts: [Product] = []
    private var categories: [String] = ["All"]

    // Filters
    private var searchText: String = "" {
        didSet { applyFilters() }
    }
    private var selectedCategory: String = "All" {
        didSet { applyFilters() }
    }

    // Selection
    private var selectedIndexPath: IndexPath?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigation()
        fetchProducts()
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = .systemBackground

        // Header
        headerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(headerView)

        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        headerLabel.font = UIFont.boldSystemFont(ofSize: 16)
        headerLabel.text = NSLocalizedString("Search/Filter", comment: "Header for search and filter section")
        headerView.addSubview(headerLabel)

        // Search Bar
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = NSLocalizedString("Search by Code, Name, or Description", comment: "Search placeholder")
        searchBar.delegate = self
        headerView.addSubview(searchBar)

        // Category Picker
        categoryPicker.translatesAutoresizingMaskIntoConstraints = false
        categoryPicker.dataSource = self
        categoryPicker.delegate = self
        headerView.addSubview(categoryPicker)

        // Table
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(ItemCell.self, forCellReuseIdentifier: "ItemCell")
        tableView.separatorStyle = .none
        tableView.rowHeight = 72
        tableView.estimatedRowHeight = 72
        view.addSubview(tableView)

        // Layout
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 140),

            headerLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 8),
            headerLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),

            searchBar.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -8),

            categoryPicker.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            categoryPicker.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 8),
            categoryPicker.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -8),
            categoryPicker.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -8),

            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupNavigation() {
        navigationItem.title = NSLocalizedString("Products", comment: "Title for products list")
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(addButtonTapped))
    }

    // MARK: - Data

    private func fetchProducts() {
        Fetcher.shared.fetchProducts { [weak self] products in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.allProducts = products
                self.setupCategories()
                self.applyFilters()
            }
        }
    }

    private func setupCategories() {
        var found: Set<String> = []
        for p in allProducts {
            found.insert(p.category)
        }
        let sortedCats = Array(found).sorted()
        categories = ["All"] + sortedCats
        categoryPicker.reloadAllComponents()

        if let idx = categories.firstIndex(of: selectedCategory) {
            categoryPicker.selectRow(idx, inComponent: 0, animated: false)
        } else {
            selectedCategory = "All"
            categoryPicker.selectRow(0, inComponent: 0, animated: false)
        }
    }

    // MARK: - Filtering

    private func applyFilters() {
        var results = allProducts

        // Text search
        let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !q.isEmpty {
            results = results.filter { product in
                let code = product.code.lowercased()
                let name = product.name.lowercased()
                let description = (product.description ?? "").lowercased()
                let supplier = (product.supplier ?? "").lowercased()
                let combined = "\(code) \(name) \(description) \(supplier)"
                return combined.contains(q)
            }
        }

        // Category filter
        if selectedCategory != "All" {
            results = results.filter { $0.category == selectedCategory }
        }

        filteredProducts = results
        tableView.reloadData()

        // Reset selection if current selection is not in filtered results
        if let idx = selectedIndexPath, idx.row < filteredProducts.count {
            tableView.selectRow(at: idx, animated: false, scrollPosition: .none)
        } else {
            selectedIndexPath = nil
        }
    }

    // MARK: - Actions

    @objc private func addButtonTapped() {
        delegate?.addNewProduct()
    }

    // MARK: - Helpers

    private func productAt(indexPath: IndexPath) -> Product {
        return filteredProducts[indexPath.row]
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension ProductListController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredProducts.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 72.0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let product = filteredProducts[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "ItemCell", for: indexPath) as! ItemCell
        cell.configure(with: product)

        // Highlight selected row
        if let selected = selectedIndexPath, selected == indexPath {
            tableView.selectRow(at: indexPath, animated: false, scrollPosition: .none)
            cell.setSelected(true, animated: false)
        } else {
            cell.setSelected(false, animated: false)
        }

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndexPath = indexPath
        let product = filteredProducts[indexPath.row]
        delegate?.didSelectProduct(product)
        // Keep the row visually selected
        tableView.deselectRow(at: indexPath, animated: true)
        tableView.selectRow(at: indexPath, animated: true, scrollPosition: .none)
    }
}

// MARK: - UIPickerViewDataSource & UIPickerViewDelegate

extension ProductListController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return categories.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return categories[row]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedCategory = categories[row]
    }
}

// MARK: - UISearchBarDelegate

extension ProductListController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}