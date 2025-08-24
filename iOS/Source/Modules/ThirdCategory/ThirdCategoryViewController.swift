import UIKit

// MARK: - Data Models

struct MasterCategory {
    let id: String
    let name: String
}

struct ThirdCategory {
    let id: String
    var name: String
    var masterCategoryId: String
}

// MARK: - Repositories Protocols

protocol MasterCategoriesRepo {
    func getAll() -> [MasterCategory]
}

protocol ThirdCategoriesRepo {
    func getAll() -> [ThirdCategory]
    func delete(id: String)
    func save(_ category: ThirdCategory)
}

// MARK: - UI Model

struct ThirdCategoryUIModel {
    let id: String
    let name: String
    let masterCategoryName: String
}

// MARK: - Mapper

class FillEntityMapper {
    func map(third: ThirdCategory, masterCategories: [MasterCategory]) -> ThirdCategoryUIModel {
        let masterName = masterCategories.first { $0.id == third.masterCategoryId }?.name ?? ""
        return ThirdCategoryUIModel(id: third.id, name: third.name, masterCategoryName: masterName)
    }
}

// MARK: - Detail View Controller

class ThirdCategoryDetailViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate {
    var masterCategories: [MasterCategory] = []
    var masterCategoriesRepo: MasterCategoriesRepo?
    var thirdCategoriesRepo: ThirdCategoriesRepo?
    var categoryToEdit: ThirdCategory?
    var onSave: (() -> Void)?
    
    private let nameTextField = UITextField()
    private let masterPicker = UIPickerView()
    private var selectedMasterIndex: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupNavigation()
        setupUI()
    }
    
    private func setupNavigation() {
        title = categoryToEdit == nil ? NSLocalizedString("Add Third Category", comment: "") : NSLocalizedString("Edit Third Category", comment: "")
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(onCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: NSLocalizedString("Save", comment: ""), style: .done, target: self, action: #selector(onSaveTapped))
    }
    
    private func setupUI() {
        nameTextField.borderStyle = .roundedRect
        nameTextField.placeholder = NSLocalizedString("Name", comment: "")
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.accessibilityIdentifier = "ThirdCategoryNameTextField"
        
        masterPicker.dataSource = self
        masterPicker.delegate = self
        masterPicker.translatesAutoresizingMaskIntoConstraints = false
        masterPicker.accessibilityIdentifier = "MasterCategoryPicker"
        
        view.addSubview(nameTextField)
        view.addSubview(masterPicker)
        
        NSLayoutConstraint.activate([
            nameTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            nameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            masterPicker.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            masterPicker.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            masterPicker.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            masterPicker.heightAnchor.constraint(equalToConstant: 150)
        ])
        
        if let category = categoryToEdit {
            nameTextField.text = category.name
            if let idx = masterCategories.firstIndex(where: { $0.id == category.masterCategoryId }) {
                selectedMasterIndex = idx
                masterPicker.selectRow(idx, inComponent: 0, animated: false)
            }
        } else {
            // Default to first
            if !masterCategories.isEmpty {
                masterPicker.selectRow(0, inComponent: 0, animated: false)
            }
        }
    }
    
    @objc private func onCancel() {
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func onSaveTapped() {
        guard let name = nameTextField.text, !name.trimmingCharacters(in: .whitespaces).isEmpty else {
            let alert = UIAlertController(title: NSLocalizedString("Validation", comment: ""),
                                          message: NSLocalizedString("Please provide a name.", comment: ""),
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        let masterId = masterCategories[selectedMasterIndex].id
        if var existing = categoryToEdit {
            existing.name = name
            existing.masterCategoryId = masterId
            thirdCategoriesRepo?.save(existing)
        } else {
            let newCategory = ThirdCategory(id: UUID().uuidString, name: name, masterCategoryId: masterId)
            thirdCategoriesRepo?.save(newCategory)
        }
        onSave?()
        dismiss(animated: true, completion: nil)
    }
    
    // MARK: - UIPickerView DataSource/Delegate
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        masterCategories.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        masterCategories[row].name
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedMasterIndex = row
    }
}

// MARK: - Third Category View Controller

class ThirdCategoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UIPickerViewDataSource, UIPickerViewDelegate, UISearchBarDelegate {
    
    // Dependencies
    private let masterCategoriesRepo: MasterCategoriesRepo
    private let thirdCategoriesRepo: ThirdCategoriesRepo
    private let fillEntityMapper: FillEntityMapper
    
    // Data
    private var masterCategories: [MasterCategory] = []
    private var allThirdCategories: [ThirdCategory] = []
    private var uiModels: [ThirdCategoryUIModel] = []
    private var selectedCategoryId: String?
    private var selectedMasterCategoryId: String?
    
    // UI
    private let tableView = UITableView()
    private let searchBar = UISearchBar()
    private let filterPicker = UIPickerView()
    private let statusLabel = UILabel()
    
    // Toolbar buttons
    private let addButton = UIButton(type: .system)
    private let editButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)
    
    // Initialization
    init(masterCategoriesRepo: MasterCategoriesRepo, thirdCategoriesRepo: ThirdCategoriesRepo, fillEntityMapper: FillEntityMapper) {
        self.masterCategoriesRepo = masterCategoriesRepo
        self.thirdCategoriesRepo = thirdCategoriesRepo
        self.fillEntityMapper = fillEntityMapper
        super.init(nibName: nil, bundle: nil)
        self.title = NSLocalizedString("Third Category", comment: "")
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // View Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadMasterCategories()
        loadThirdCategories()
        applyFilterAndReload(animated: false)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        // Navigation
        navigationItem.rightBarButtonItem = UIBarButtonItem(customView: makeToolbar())
        
        // Search
        searchBar.placeholder = NSLocalizedString("Search", comment: "")
        searchBar.delegate = self
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.accessibilityIdentifier = "ThirdCategorySearchBar"
        view.addSubview(searchBar)
        
        // Filter Picker
        filterPicker.dataSource = self
        filterPicker.delegate = self
        filterPicker.translatesAutoresizingMaskIntoConstraints = false
        filterPicker.accessibilityIdentifier = "MasterCategoryFilterPicker"
        view.addSubview(filterPicker)
        
        // Table
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.accessibilityIdentifier = "ThirdCategoryTableView"
        view.addSubview(tableView)
        
        // Status
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.textAlignment = .left
        statusLabel.font = UIFont.systemFont(ofSize: 14)
        statusLabel.accessibilityIdentifier = "ThirdCategoryStatusLabel"
        view.addSubview(statusLabel)
        
        // Constraints
        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: guide.topAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            
            filterPicker.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            filterPicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            filterPicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            filterPicker.heightAnchor.constraint(equalToConstant: 120),
            
            tableView.topAnchor.constraint(equalTo: filterPicker.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 0),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 0),
            tableView.bottomAnchor.constraint(equalTo: statusLabel.topAnchor, constant: -8),
            
            statusLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            statusLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            statusLabel.bottomAnchor.constraint(equalTo: guide.bottomAnchor, constant: -8),
            statusLabel.heightAnchor.constraint(equalToConstant: 20)
        ])
    }
    
    private func makeToolbar() -> UIView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        
        addButton.setTitle(NSLocalizedString("Add", comment: ""), for: .normal)
        editButton.setTitle(NSLocalizedString("Edit", comment: ""), for: .normal)
        deleteButton.setTitle(NSLocalizedString("Delete", comment: ""), for: .normal)
        refreshButton.setTitle(NSLocalizedString("Refresh", comment: ""), for: .normal)
        
        [addButton, editButton, deleteButton, refreshButton].forEach { btn in
            btn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
            btn.setTitleColor(.systemBlue, for: .normal)
            btn.addTarget(self, action: #selector(onToolbarAction(_:)), for: .touchUpInside)
            btn.isEnabled = true
        }
        
        stack.addArrangedSubview(addButton)
        stack.addArrangedSubview(editButton)
        stack.addArrangedSubview(deleteButton)
        stack.addArrangedSubview(refreshButton)
        
        // Initial enable state
        editButton.isEnabled = false
        deleteButton.isEnabled = false
        
        return stack
    }
    
    // MARK: - Data Loading
    
    private func loadMasterCategories() {
        masterCategories = masterCategoriesRepo.getAll()
        filterPicker.reloadAllComponents()
        // Default selection: All
        selectedMasterCategoryId = nil
        if masterCategories.isEmpty {
            // no categories
        } else {
            filterPicker.selectRow(0, inComponent: 0, animated: false)
        }
    }
    
    private func loadThirdCategories() {
        allThirdCategories = thirdCategoriesRepo.getAll()
    }
    
    // MARK: - Data Binding & Filtering
    
    private func applyFilterAndReload(animated: Bool) {
        var filtered = allThirdCategories
        
        // Filter by Master Category
        if let filterId = selectedMasterCategoryId {
            filtered = filtered.filter { $0.masterCategoryId == filterId }
        }
        
        // Search
        let query = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !query.isEmpty {
            filtered = filtered.filter { $0.name.range(of: query, options: .caseInsensitive) != nil }
        }
        
        // Map to UI models
        uiModels = filtered.map { fillEntityMapper.map(third: $0, masterCategories: masterCategories) }
        // Sort by name
        uiModels.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        
        // Bind to table
        tableView.reloadData()
        
        // Update status
        statusLabel.text = NSLocalizedString("Total: ", comment: "") + "\(uiModels.count)"
        
        // Clear selection if current selected item isn't visible
        if let selectedId = selectedCategoryId {
            let stillVisible = uiModels.contains { $0.id == selectedId }
            if !stillVisible {
                selectedCategoryId = nil
                editButton.isEnabled = false
                deleteButton.isEnabled = false
                if let index = tableView.indexPathsForSelectedRows?.first {
                    tableView.deselectRow(at: index, animated: true)
                }
            }
        } else {
            editButton.isEnabled = false
            deleteButton.isEnabled = false
        }
    }
    
    // MARK: - Actions
    
    @objc private func onToolbarAction(_ sender: UIButton) {
        let title = sender.currentTitle ?? ""
        if title == NSLocalizedString("Add", comment: "") {
            presentDetailForAdd()
        } else if title == NSLocalizedString("Edit", comment: "") {
            presentDetailForEdit()
        } else if title == NSLocalizedString("Delete", comment: "") {
            confirmAndDeleteSelected()
        } else if title == NSLocalizedString("Refresh", comment: "") {
            refreshData()
        }
    }
    
    private func presentDetailForAdd() {
        let detailVC = ThirdCategoryDetailViewController()
        detailVC.masterCategories = masterCategories
        detailVC.masterCategoriesRepo = masterCategoriesRepo
        detailVC.thirdCategoriesRepo = thirdCategoriesRepo
        detailVC.onSave = { [weak self] in
            self?.dismiss(animated: true, completion: {
                self?.loadThirdCategories()
                self?.applyFilterAndReload(animated: true)
                self?.showMessage(NSLocalizedString("Saved successfully.", comment: ""))
            })
        }
        let nav = UINavigationController(rootViewController: detailVC)
        present(nav, animated: true, completion: nil)
    }
    
    private func presentDetailForEdit() {
        guard let selectedModel = uiModels.first(where: { $0.id == selectedCategoryId }) else { return }
        guard let existing = allThirdCategories.first(where: { $0.id == selectedModel.id }) else { return }
        let detailVC = ThirdCategoryDetailViewController()
        detailVC.masterCategories = masterCategories
        detailVC.masterCategoriesRepo = masterCategoriesRepo
        detailVC.thirdCategoriesRepo = thirdCategoriesRepo
        detailVC.categoryToEdit = existing
        detailVC.onSave = { [weak self] in
            self?.dismiss(animated: true, completion: {
                self?.loadThirdCategories()
                self?.applyFilterAndReload(animated: true)
                self?.showMessage(NSLocalizedString("Saved successfully.", comment: ""))
            })
        }
        let nav = UINavigationController(rootViewController: detailVC)
        present(nav, animated: true, completion: nil)
    }
    
    private func confirmAndDeleteSelected() {
        guard let id = selectedCategoryId else { return }
        let alert = UIAlertController(title: NSLocalizedString("Confirm", comment: ""), message: NSLocalizedString("Are you sure you want to delete this item?", comment: ""), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: NSLocalizedString("Delete", comment: ""), style: .destructive, handler: { [weak self] _ in
            self?.thirdCategoriesRepo.delete(id: id)
            self?.loadThirdCategories()
            self?.applyFilterAndReload(animated: true)
            self?.showMessage(NSLocalizedString("Deleted successfully.", comment: ""))
        }))
        present(alert, animated: true, completion: nil)
    }
    
    private func refreshData() {
        loadMasterCategories()
        loadThirdCategories()
        applyFilterAndReload(animated: true)
    }
    
    private func showMessage(_ text: String) {
        statusLabel.text = text
        // Could add a transient toast if desired
    }
    
    // MARK: - UITableView DataSource & Delegate
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        uiModels.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "ThirdCategoryCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "ThirdCategoryCell")
        let model = uiModels[indexPath.row]
        cell.textLabel?.text = model.name
        cell.detailTextLabel?.text = model.masterCategoryName
        cell.accessibilityIdentifier = "ThirdCategoryCell_\(model.id)"
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let model = uiModels[indexPath.row]
        selectedCategoryId = model.id
        editButton.isEnabled = true
        deleteButton.isEnabled = true
    }
    
    func tableView(_ tableView: UITableView, didDeselectRowAt indexPath: IndexPath) {
        // Update selection state when user deselects
        if let current = tableView.indexPathsForSelectedRows?.first {
            // keep last selection
            let model = uiModels[current.row]
            selectedCategoryId = model.id
            editButton.isEnabled = true
            deleteButton.isEnabled = true
        } else {
            selectedCategoryId = nil
            editButton.isEnabled = false
            deleteButton.isEnabled = false
        }
    }
    
    // MARK: - UISearchBar Delegate
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applyFilterAndReload(animated: false)
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    // MARK: - UIPickerView DataSource & Delegate
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        // "All" + masterCategories
        return masterCategories.count + 1
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if row == 0 {
            return NSLocalizedString("All", comment: "")
        } else {
            return masterCategories[row - 1].name
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if row == 0 {
            selectedMasterCategoryId = nil
        } else {
            selectedMasterCategoryId = masterCategories[row - 1].id
        }
        applyFilterAndReload(animated: true)
    }
}

// MARK: - Example Usage (Dependency Injection)
// The following code demonstrates how to instantiate ThirdCategoryViewController with concrete repositories.
// In a real application, this would be done in the app's coordinator or similar assembly.

class InMemoryMasterCategoriesRepo: MasterCategoriesRepo {
    private let data: [MasterCategory] = [
        MasterCategory(id: "m1", name: "Fruits"),
        MasterCategory(id: "m2", name: "Vegetables")
    ]
    func getAll() -> [MasterCategory] {
        data
    }
}

class InMemoryThirdCategoriesRepo: ThirdCategoriesRepo {
    private var data: [ThirdCategory] = [
        ThirdCategory(id: "t1", name: "Citrus", masterCategoryId: "m1"),
        ThirdCategory(id: "t2", name: "Berries", masterCategoryId: "m1"),
        ThirdCategory(id: "t3", name: "Leafy", masterCategoryId: "m2")
    ]
    func getAll() -> [ThirdCategory] {
        data
    }
    func delete(id: String) {
        data.removeAll { $0.id == id }
    }
    func save(_ category: ThirdCategory) {
        if let index = data.firstIndex(where: { $0.id == category.id }) {
            data[index] = category
        } else {
            data.append(category)
        }
    }
}

// Example of how to instantiate the controller (to be used in AppDelegate or SceneDelegate)
// let thirdCatVC = ThirdCategoryViewController(
//     masterCategoriesRepo: InMemoryMasterCategoriesRepo(),
//     thirdCategoriesRepo: InMemoryThirdCategoriesRepo(),
//     fillEntityMapper: FillEntityMapper()
// )