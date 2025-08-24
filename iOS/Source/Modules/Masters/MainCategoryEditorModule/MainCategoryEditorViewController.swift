import UIKit

protocol CategoryEditorDelegate: AnyObject {
    func didSave(category: MainCategory)
}

final class CategoryEditorViewController: UIViewController {
    private let repo: MasterCategoriesRepo
    private var editingCategory: MainCategory?
    weak var delegate: CategoryEditorDelegate?

    private let nameField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = NSLocalizedString("Name", comment: "Name placeholder")
        return tf
    }()

    private let codeField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = NSLocalizedString("Code", comment: "Code placeholder")
        return tf
    }()

    init(repo: MasterCategoriesRepo, category: MainCategory? = nil) {
        self.repo = repo
        self.editingCategory = category
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let stack = UIStackView(arrangedSubviews: [nameField, codeField])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20)
        ])

        if let cat = editingCategory {
            nameField.text = cat.name
            codeField.text = cat.code
            self.title = NSLocalizedString("Edit Category", comment: "Edit category title")
        } else {
            self.title = NSLocalizedString("New Category", comment: "New category title")
        }

        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: NSLocalizedString("Save", comment: "Save button"), style: .done, target: self, action: #selector(saveTapped))
    }

    @objc private func cancelTapped() {
        dismiss(animated: true, completion: nil)
    }

    @objc private func saveTapped() {
        let trimmedName = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmedName.isEmpty else {
            showAlert(NSLocalizedString("Name is required.", comment: "Validation"))
            return
        }
        let trimmedCode = codeField.text?.trimmingCharacters(in: .whitespacesAndNewlines)
        let domainId = editingCategory?.id ?? ""
        let domain = MainCategory(id: domainId, name: trimmedName, code: trimmedCode)

        repo.isNameUnique(trimmedName, excludingId: editingCategory?.id) { [weak self] isUnique in
            guard let self = self else { return }
            if !isUnique {
                DispatchQueue.main.async {
                    self.showAlert(NSLocalizedString("Name must be unique.", comment: "Validation"))
                }
                return
            }
            if let existing = self.editingCategory, !existing.id.isEmpty {
                var updated = domain
                updated.id = existing.id
                self.repo.updateCategory(updated) { result in
                    switch result {
                    case .success(let cat):
                        DispatchQueue.main.async {
                            self.delegate?.didSave(category: cat)
                            NotificationCenter.default.post(name: .masterCategoriesChanged, object: nil)
                            self.dismiss(animated: true, completion: nil)
                        }
                    case .failure(let error):
                        DispatchQueue.main.async { self.showAlert(error.localizedDescription) }
                    }
                }
            } else {
                self.repo.createCategory(domain) { result in
                    switch result {
                    case .success(let cat):
                        DispatchQueue.main.async {
                            self.delegate?.didSave(category: cat)
                            NotificationCenter.default.post(name: .masterCategoriesChanged, object: nil)
                            self.dismiss(animated: true, completion: nil)
                        }
                    case .failure(let error):
                        DispatchQueue.main.async { self.showAlert(error.localizedDescription) }
                    }
                }
            }
        }
    }

    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Validation", comment: "Validation title"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default))
        present(alert, animated: true)
    }
}

final class MainCategoryEditorViewController: UIViewController {
    private let container: DependencyContainerProtocol
    private var repository: MasterCategoriesRepo { container.masterCategoriesRepo }

    private var categories: [MainCategory] = []
    private let tableView = UITableView()
    private var currentPage = 1
    private let pageSize = 20
    private var isLoading = false
    private var filterText: String? = nil

    private let searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = NSLocalizedString("Search categories", comment: "Search placeholder")
        return sb
    }()

    init(container: DependencyContainerProtocol = DependencyContainer.shared) {
        self.container = container
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("Main Categories", comment: "Main categories title")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add, target: self, action: #selector(didTapAdd))

        searchBar.delegate = self
        searchBar.sizeToFit()
        tableView.tableHeaderView = searchBar

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        fetchCategories(refresh: true)

        NotificationCenter.default.addObserver(self, selector: #selector(handleExternalChange), name: .masterCategoriesChanged, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func handleExternalChange() {
        fetchCategories(refresh: true)
    }

    @objc private func didTapAdd() {
        let editor = CategoryEditorViewController(repo: repository, category: nil)
        editor.delegate = self
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
    }

    private func fetchCategories(refresh: Bool) {
        if isLoading { return }
        isLoading = true
        if refresh {
            currentPage = 1
            categories.removeAll()
        }
        repository.fetchCategories(page: currentPage, pageSize: pageSize, filter: filterText) { [weak self] result in
            guard let self = self else { return }
            self.isLoading = false
            switch result {
            case .success(let newCats):
                self.categories.append(contentsOf: newCats)
                DispatchQueue.main.async {
                    self.tableView.reloadData()
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.showAlert(error.localizedDescription)
                }
            }
        }
    }

    private func showAlert(_ message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: "Error title"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default))
        present(alert, animated: true)
    }
}

extension MainCategoryEditorViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        categories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cat = categories[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "CategoryCell")
        cell.textLabel?.text = cat.name
        cell.detailTextLabel?.text = cat.code ?? ""
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cat = categories[indexPath.row]
        let editor = CategoryEditorViewController(repo: repository, category: cat)
        editor.delegate = self
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
        tableView.deselectRow(at: indexPath, animated: true)
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let cat = categories[indexPath.row]
        let delete = UIContextualAction(style: .destructive, title: NSLocalizedString("Delete", comment: "Delete")) { [weak self] action, completion in
            guard let self = self else { completion(true); return }
            self.repository.deleteCategory(cat.id) { result in
                switch result {
                case .success:
                    DispatchQueue.main.async {
                        self.categories.remove(at: indexPath.row)
                        self.tableView.deleteRows(at: [indexPath], with: .automatic)
                        NotificationCenter.default.post(name: .masterCategoriesChanged, object: nil)
                    }
                    completion(true)
                case .failure(let error):
                    DispatchQueue.main.async {
                        self.showAlert(error.localizedDescription)
                    }
                    completion(true)
                }
            }
        }
        let config = UISwipeActionsConfiguration(actions: [delete])
        return config
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let offsetY = scrollView.contentOffset.y
        let contentHeight = scrollView.contentSize.height
        if offsetY > contentHeight - scrollView.frame.size.height - 100 {
            if !isLoading {
                currentPage += 1
                fetchCategories(refresh: false)
            }
        }
    }
}

extension MainCategoryEditorViewController: CategoryEditorDelegate {
    func didSave(category: MainCategory) {
        fetchCategories(refresh: true)
    }
}

extension MainCategoryEditorViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        filterText = searchText.isEmpty ? nil : searchText
        fetchCategories(refresh: true)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}