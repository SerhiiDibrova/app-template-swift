// package com.example.app
import UIKit

// MARK: - UI Models

public struct CategoryUIModel {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct CategoryFormMainViewModel {
    public let categories: [CategoryUIModel]
    public let isLoading: Bool
    public let errorMessage: String?

    public init(categories: [CategoryUIModel], isLoading: Bool = false, errorMessage: String? = nil) {
        self.categories = categories
        self.isLoading = isLoading
        self.errorMessage = errorMessage
    }
}

// MARK: - Protocols

public protocol CategoryFormMainView: AnyObject {
    func renderCategories(_ viewModel: CategoryFormMainViewModel)
    func showLoading(_ isLoading: Bool)
    func showError(_ message: String?)
}

public protocol CategoryFormMainPresenter: AnyObject {
    func didTapAddCategory()
    func didSelectCategory(at index: Int)
    func didDeleteCategory(at index: Int)
}

// MARK: - ViewController

public final class CategoryFormMainViewController: UIViewController, CategoryFormMainView, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    public weak var presenter: CategoryFormMainPresenter?

    private let tableView = UITableView()
    private let searchBar = UISearchBar()
    private var addButton: UIBarButtonItem!
    private let loadingIndicator = UIActivityIndicatorView(style: .large)

    private var currentViewModel: CategoryFormMainViewModel?
    private var items: [CategoryUIModel] = []

    // MARK: - Initialization

    public init(presenter: CategoryFormMainPresenter) {
        self.presenter = presenter
        super.init(nibName: nil, bundle: nil)
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    // MARK: - Lifecycle

    public override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        applyLocalization()
        bindUIActions()
    }

    // MARK: - UI Setup

    private func configureUI() {
        view.backgroundColor = .systemBackground

        // Navigation
        addButton = UIBarButtonItem(title: NSLocalizedString("CategoryForm_AddButton", comment: "Add category button"), style: .plain, target: self, action: #selector(didTapAddCategory))
        addButton.accessibilityLabel = NSLocalizedString("CategoryForm_AddButton_A11y", comment: "Add new category accessibility label")
        navigationItem.rightBarButtonItem = addButton

        // Search
        searchBar.delegate = self
        searchBar.placeholder = NSLocalizedString("CategoryForm_SearchPlaceholder", comment: "Search categories")
        // Attach search bar as table header
        searchBar.sizeToFit()
        tableView.tableHeaderView = searchBar

        // Table
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")
        view.addSubview(tableView)

        // Loading
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = true
        view.addSubview(loadingIndicator)

        // Constraints
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func applyLocalization() {
        // Title could be localized as well
        self.title = NSLocalizedString("CategoryForm_Title", comment: "Title for category form screen")
    }

    private func bindUIActions() {
        // All actions bound via selectors or delegates
    }

    // MARK: - User Actions

    @objc private func didTapAddCategory() {
        presenter?.didTapAddCategory()
    }

    // MARK: - CategoryFormMainView

    public func renderCategories(_ viewModel: CategoryFormMainViewModel) {
        currentViewModel = viewModel
        items = viewModel.categories
        tableView.reloadData()
        showLoading(viewModel.isLoading)
        if let error = viewModel.errorMessage {
            showError(error)
        }
    }

    public func showLoading(_ isLoading: Bool) {
        if isLoading {
            loadingIndicator.startAnimating()
            view.isUserInteractionEnabled = false
        } else {
            loadingIndicator.stopAnimating()
            view.isUserInteractionEnabled = true
        }
    }

    public func showError(_ message: String?) {
        guard let message = message else { return }
        let alert = UIAlertController(title: NSLocalizedString("CategoryForm_Error_Title", comment: "Error title"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("CategoryForm_Error_Dismiss", comment: "Dismiss error"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    // MARK: - UITableViewDataSource

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        let model = items[indexPath.row]
        cell.textLabel?.text = model.name
        cell.accessibilityLabel = model.name
        return cell
    }

    // MARK: - UITableViewDelegate

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter?.didSelectCategory(at: indexPath.row)
    }

    public func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        // Enable swipe-to-delete
        return .delete
    }

    public func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            presenter?.didDeleteCategory(at: indexPath.row)
        }
    }

    // MARK: - UISearchBarDelegate

    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        // Hook for future search filtering implementation
        // Currently, business logic stays in Presenter/Interactor
    }

    public func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        // Hook for triggering filter in Presenter in the future
    }
}