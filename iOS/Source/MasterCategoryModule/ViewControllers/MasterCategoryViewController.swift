package com.example.mastercategory

import UIKit

class MasterCategoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    private let viewModel: MasterCategoryViewModel
    private let coordinator: MasterCategoryCoordinator

    private let searchBar = UISearchBar()
    private let tableView = UITableView()
    private let refreshControl = UIRefreshControl()

    private let bottomToolbar = UIView()
    private let stackView = UIStackView()

    private let addProductButton = UIButton(type: .system)
    private let addMainCategoryButton = UIButton(type: .system)
    private let addVendorButton = UIButton(type: .system)
    private let addBrandButton = UIButton(type: .system)
    private let addSecondCategoryButton = UIButton(type: .system)
    private let addThirdCategoryButton = UIButton(type: .system)

    init(viewModel: MasterCategoryViewModel, coordinator: MasterCategoryCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = NSLocalizedString("Master Categories", comment: "")

        searchBar.placeholder = NSLocalizedString("Search", comment: "")
        searchBar.delegate = self
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.isAccessibilityElement = true
        searchBar.accessibilityLabel = NSLocalizedString("Search Master Categories", comment: "")

        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(MasterCategoryTableViewCell.self, forCellReuseIdentifier: "MasterCategoryTableViewCell")
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        refreshControl.accessibilityLabel = NSLocalizedString("Refresh Master Categories", comment: "")

        bottomToolbar.translatesAutoresizingMaskIntoConstraints = false
        bottomToolbar.backgroundColor = .secondarySystemBackground

        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false

        configureButton(addProductButton, title: NSLocalizedString("Add Product", comment: ""), action: #selector(addProductTapped), accessibilityLabel: NSLocalizedString("Add Product", comment: ""))
        configureButton(addMainCategoryButton, title: NSLocalizedString("Add Main Category", comment: ""), action: #selector(addMainCategoryTapped), accessibilityLabel: NSLocalizedString("Add Main Category", comment: ""))
        configureButton(addVendorButton, title: NSLocalizedString("Add Vendor", comment: ""), action: #selector(addVendorTapped), accessibilityLabel: NSLocalizedString("Add Vendor", comment: ""))
        configureButton(addBrandButton, title: NSLocalizedString("Add Brand", comment: ""), action: #selector(addBrandTapped), accessibilityLabel: NSLocalizedString("Add Brand", comment: ""))
        configureButton(addSecondCategoryButton, title: NSLocalizedString("Add Second Category", comment: ""), action: #selector(addSecondCategoryTapped), accessibilityLabel: NSLocalizedString("Add Second Category", comment: ""))
        configureButton(addThirdCategoryButton, title: NSLocalizedString("Add Third Category", comment: ""), action: #selector(addThirdCategoryTapped), accessibilityLabel: NSLocalizedString("Add Third Category", comment: ""))

        stackView.addArrangedSubview(addProductButton)
        stackView.addArrangedSubview(addMainCategoryButton)
        stackView.addArrangedSubview(addVendorButton)
        stackView.addArrangedSubview(addBrandButton)
        stackView.addArrangedSubview(addSecondCategoryButton)
        stackView.addArrangedSubview(addThirdCategoryButton)

        bottomToolbar.addSubview(stackView)

        view.addSubview(searchBar)
        view.addSubview(tableView)
        view.addSubview(bottomToolbar)

        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 44),

            tableView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomToolbar.topAnchor),

            bottomToolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomToolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomToolbar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bottomToolbar.heightAnchor.constraint(equalToConstant: 60),

            stackView.leadingAnchor.constraint(equalTo: bottomToolbar.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: bottomToolbar.trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(equalTo: bottomToolbar.topAnchor, constant: 8),
            stackView.bottomAnchor.constraint(equalTo: bottomToolbar.bottomAnchor, constant: -8)
        ])
    }

    private func configureButton(_ button: UIButton, title: String, action: Selector, accessibilityLabel: String) {
        button.setTitle(title, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        button.accessibilityLabel = accessibilityLabel
        button.translatesAutoresizingMaskIntoConstraints = false
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
    }

    private func bindViewModel() {
        viewModel.onDataUpdated = { [weak self] in
            DispatchQueue.main.async {
                self?.updateUI()
            }
        }
        viewModel.onError = { [weak self] error in
            DispatchQueue.main.async {
                self?.presentErrorAlert(error)
            }
        }
    }

    private func updateUI() {
        tableView.reloadData()
        if refreshControl.isRefreshing {
            refreshControl.endRefreshing()
        }
    }

    @objc private func handleRefresh() {
        viewModel.refresh()
    }

    // MARK: - Actions

    @objc private func addProductTapped() {
        coordinator.presentAddProductFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    @objc private func addMainCategoryTapped() {
        coordinator.presentAddMainCategoryFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    @objc private func addVendorTapped() {
        coordinator.presentAddVendorFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    @objc private func addBrandTapped() {
        coordinator.presentAddBrandFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    @objc private func addSecondCategoryTapped() {
        coordinator.presentAddSecondCategoryFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    @objc private func addThirdCategoryTapped() {
        coordinator.presentAddThirdCategoryFlow(from: self) { [weak self] in
            self?.viewModel.refresh()
        }
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.currentData.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "MasterCategoryTableViewCell", for: indexPath) as? MasterCategoryTableViewCell else {
            return UITableViewCell()
        }
        cell.model = viewModel.currentData[indexPath.row]
        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.filterData(with: searchText)
    }
    
    private func presentErrorAlert(_ error: Error) {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""), message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}