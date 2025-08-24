import UIKit

// Domain Model
struct MainCategory {
    var id: UUID
    var code: String
    var name: String
    var description: String
    var isActive: Bool
}

// UI Binding Model
struct MainCategoryUIModel {
    var id: UUID?
    var code: String
    var name: String
    var description: String
    var isActive: Bool
}

// Repository Protocol
protocol MainCategoryRepositoryProtocol {
    func fetchAll() -> [MainCategory]
    func add(_ category: MainCategory) throws -> MainCategory
    func update(_ category: MainCategory) throws -> MainCategory
    func delete(_ id: UUID) throws
    func existsCode(_ code: String, excludingId: UUID?) -> Bool
}

// Repository Errors
enum RepositoryError: Error {
    case duplicateCode
    case notFound
}

// In-Memory Repository Implementation
class InMemoryMainCategoryRepository: MainCategoryRepositoryProtocol {
    private var items: [MainCategory] = []
    
    func fetchAll() -> [MainCategory] {
        return items
    }
    
    func add(_ category: MainCategory) throws -> MainCategory {
        if existsCode(category.code, excludingId: nil) {
            throw RepositoryError.duplicateCode
        }
        items.append(category)
        return category
    }
    
    func update(_ category: MainCategory) throws -> MainCategory {
        guard let idx = items.firstIndex(where: { $0.id == category.id }) else {
            throw RepositoryError.notFound
        }
        if existsCode(category.code, excludingId: category.id) {
            throw RepositoryError.duplicateCode
        }
        items[idx] = category
        return category
    }
    
    func delete(_ id: UUID) throws {
        guard let idx = items.firstIndex(where: { $0.id == id }) else {
            throw RepositoryError.notFound
        }
        items.remove(at: idx)
    }
    
    func existsCode(_ code: String, excludingId: UUID?) -> Bool {
        return items.contains { $0.code.compare(code, options: .caseInsensitive) == .orderedSame && ($0.id != excludingId) }
    }
}

// Mapper Protocol
protocol MainCategoryMapperProtocol {
    func toUI(_ domain: MainCategory) -> MainCategoryUIModel
    func toDomain(_ ui: MainCategoryUIModel) -> MainCategory
}

// Mapper Implementation
class MainCategoryMapper: MainCategoryMapperProtocol {
    func toUI(_ domain: MainCategory) -> MainCategoryUIModel {
        return MainCategoryUIModel(
            id: domain.id,
            code: domain.code,
            name: domain.name,
            description: domain.description,
            isActive: domain.isActive
        )
    }
    
    func toDomain(_ ui: MainCategoryUIModel) -> MainCategory {
        let id = ui.id ?? UUID()
        return MainCategory(
            id: id,
            code: ui.code,
            name: ui.name,
            description: ui.description,
            isActive: ui.isActive
        )
    }
}

// Main View Controller
class FormMainCategoryViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {
    
    // Dependencies
    private var repository: MainCategoryRepositoryProtocol!
    private var mapper: MainCategoryMapperProtocol!
    
    // Data
    private var allCategories: [MainCategory] = []
    private var filteredCategories: [MainCategory] = []
    private var selectedCategoryUI: MainCategoryUIModel?
    private var originalEditingDomain: MainCategory?
    private var isCreatingNew: Bool = false
    
    // UI Elements
    private let searchBar = UISearchBar()
    private let totalKPI = UILabel()
    private let activeKPI = UILabel()
    private let inactiveKPI = UILabel()
    
    private let tableView = UITableView()
    
    private let codeField = UITextField()
    private let nameField = UITextField()
    private let descriptionField = UITextView()
    private let isActiveSwitch = UISwitch()
    
    private let newButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    
    // KPI Container
    private var kpiStackView = UIStackView()
    
    // UI Helpers
    private func localized(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupDependencies()
        setupUI()
        loadData()
        updateKPIs()
        clearEditorNeutral()
    }
    
    private func setupDependencies() {
        // Initialize repository and mapper
        self.repository = InMemoryMainCategoryRepository()
        self.mapper = MainCategoryMapper()
    }
    
    private func setupUI() {
        // Search Bar
        searchBar.placeholder = localized("SearchPlaceholder")
        searchBar.delegate = self
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.accessibilityLabel = localized("SearchBar")
        view.addSubview(searchBar)
        
        // KPI Strip
        totalKPI.text = "-"
        activeKPI.text = "-"
        inactiveKPI.text = "-"
        totalKPI.textAlignment = .center
        activeKPI.textAlignment = .center
        inactiveKPI.textAlignment = .center
        
        let totalItem = KPIItem(label: localized("Total"), valueLabel: totalKPI)
        let activeItem = KPIItem(label: localized("Active"), valueLabel: activeKPI)
        let inactiveItem = KPIItem(label: localized("Inactive"), valueLabel: inactiveKPI)
        
        kpiStackView = UIStackView(arrangedSubviews: [totalItem, activeItem, inactiveItem])
        kpiStackView.axis = .horizontal
        kpiStackView.alignment = .center
        kpiStackView.distribution = .fillEqually
        kpiStackView.spacing = 8
        kpiStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(kpiStackView)
        
        // Master-Detail Split
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryCell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.accessibilityLabel = localized("CategoriesTable")
        view.addSubview(tableView)
        
        // Detail Editor
        let editorContainer = UIView()
        editorContainer.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.layer.borderWidth = 1
        editorContainer.layer.borderColor = UIColor.separator.cgColor
        editorContainer.layer.cornerRadius = 8
        view.addSubview(editorContainer)
        
        // Editor subviews
        let codeLabel = UILabel()
        codeLabel.text = localized("Code")
        codeLabel.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(codeLabel)
        
        codeField.borderStyle = .roundedRect
        codeField.translatesAutoresizingMaskIntoConstraints = false
        codeField.accessibilityLabel = localized("CodeField")
        editorContainer.addSubview(codeField)
        
        let nameLabel = UILabel()
        nameLabel.text = localized("Name")
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(nameLabel)
        
        nameField.borderStyle = .roundedRect
        nameField.translatesAutoresizingMaskIntoConstraints = false
        nameField.accessibilityLabel = localized("NameField")
        editorContainer.addSubview(nameField)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = localized("Description")
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(descriptionLabel)
        
        descriptionField.layer.borderWidth = 1
        descriptionField.layer.borderColor = UIColor.separator.cgColor
        descriptionField.layer.cornerRadius = 6
        descriptionField.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(descriptionField)
        
        let activeLabel = UILabel()
        activeLabel.text = localized("IsActive")
        activeLabel.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(activeLabel)
        
        isActiveSwitch.translatesAutoresizingMaskIntoConstraints = false
        editorContainer.addSubview(isActiveSwitch)
        
        // Buttons
        newButton.setTitle(localized("New"), for: .normal)
        newButton.addTarget(self, action: #selector(didTapNew), for: .touchUpInside)
        newButton.translatesAutoresizingMaskIntoConstraints = false
        newButton.accessibilityLabel = localized("NewButton")
        view.addSubview(newButton)
        
        saveButton.setTitle(localized("Save"), for: .normal)
        saveButton.addTarget(self, action: #selector(didTapSave), for: .touchUpInside)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.accessibilityLabel = localized("SaveButton")
        view.addSubview(saveButton)
        
        deleteButton.setTitle(localized("Delete"), for: .normal)
        deleteButton.addTarget(self, action: #selector(didTapDelete), for: .touchUpInside)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.accessibilityLabel = localized("DeleteButton")
        view.addSubview(deleteButton)
        
        cancelButton.setTitle(localized("Cancel"), for: .normal)
        cancelButton.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.accessibilityLabel = localized("CancelButton")
        view.addSubview(cancelButton)
        
        // Layout Constraints
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            
            // KPI
            kpiStackView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            kpiStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            kpiStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            kpiStackView.heightAnchor.constraint(equalToConstant: 40),
            
            // Master-Detail
            tableView.topAnchor.constraint(equalTo: kpiStackView.bottomAnchor, constant: 8),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -12),
            tableView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.42),
            
            editorContainer.topAnchor.constraint(equalTo: kpiStackView.bottomAnchor, constant: 8),
            editorContainer.leadingAnchor.constraint(equalTo: tableView.trailingAnchor, constant: 12),
            editorContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            editorContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -12)
        ])
        
        // Editor subviews constraints
        NSLayoutConstraint.activate([
            codeLabel.topAnchor.constraint(equalTo: editorContainer.topAnchor, constant: 12),
            codeLabel.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            codeLabel.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            
            codeField.topAnchor.constraint(equalTo: codeLabel.bottomAnchor, constant: 6),
            codeField.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            codeField.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            
            nameLabel.topAnchor.constraint(equalTo: codeField.bottomAnchor, constant: 12),
            nameLabel.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            
            nameField.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            nameField.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            nameField.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            
            descriptionLabel.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 12),
            descriptionLabel.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            descriptionLabel.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            
            descriptionField.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 6),
            descriptionField.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            descriptionField.trailingAnchor.constraint(equalTo: editorContainer.trailingAnchor, constant: -12),
            descriptionField.heightAnchor.constraint(equalToConstant: 120),
            
            activeLabel.topAnchor.constraint(equalTo: descriptionField.bottomAnchor, constant: 12),
            activeLabel.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            
            isActiveSwitch.centerYAnchor.constraint(equalTo: activeLabel.centerYAnchor),
            isActiveSwitch.leadingAnchor.constraint(equalTo: activeLabel.trailingAnchor, constant: 8),
            
            newButton.topAnchor.constraint(equalTo: descriptionField.bottomAnchor, constant: 18),
            newButton.leadingAnchor.constraint(equalTo: editorContainer.leadingAnchor, constant: 12),
            
            saveButton.centerYAnchor.constraint(equalTo: newButton.centerYAnchor),
            saveButton.leadingAnchor.constraint(equalTo: newButton.trailingAnchor, constant: 12),
            
            deleteButton.centerYAnchor.constraint(equalTo: newButton.centerYAnchor),
            deleteButton.leadingAnchor.constraint(equalTo: saveButton.trailingAnchor, constant: 12),
            
            cancelButton.centerYAnchor.constraint(equalTo: newButton.centerYAnchor),
            cancelButton.leadingAnchor.constraint(equalTo: deleteButton.trailingAnchor, constant: 12),
            cancelButton.trailingAnchor.constraint(lessThanOrEqualTo: editorContainer.trailingAnchor, constant: -12)
        ])
        
        // Keyboard return behavior
        codeField.returnKeyType = .done
        nameField.returnKeyType = .done
        descriptionField.returnKeyType = .default
    }
    
    // KPI Row Helper
    private func KPIItem(label: String, valueLabel: UILabel) -> UIView {
        let container = UIStackView()
        container.axis = .vertical
        container.alignment = .center
        container.spacing = 4
        container.translatesAutoresizingMaskIntoConstraints = false
        
        valueLabel.font = UIFont.boldSystemFont(ofSize: 16)
        valueLabel.text = "-"
        valueLabel.textAlignment = .center
        
        let name = UILabel()
        name.text = label
        name.font = UIFont.systemFont(ofSize: 12)
        name.textColor = .secondaryLabel
        name.textAlignment = .center
        
        container.addArrangedSubview(valueLabel)
        container.addArrangedSubview(name)
        
        return container
    }
    
    // Data Loading
    private func loadData() {
        let all = repository.fetchAll()
        allCategories = all
        filteredCategories = all
        tableView.reloadData()
    }
    
    // KPI Update
    private func updateKPIs() {
        let total = filteredCategories.count
        let active = filteredCategories.filter { $0.isActive }.count
        let inactive = total - active
        totalKPI.text = "\(total)"
        activeKPI.text = "\(active)"
        inactiveKPI.text = "\(inactive)"
    }
    
    // Editor Helpers
    private func clearEditorNeutral() {
        isCreatingNew = false
        selectedCategoryUI = nil
        originalEditingDomain = nil
        codeField.text = ""
        nameField.text = ""
        descriptionField.text = ""
        isActiveSwitch.isOn = true
        // Disable edit actions until a row is selected
        saveButton.isEnabled = false
        deleteButton.isEnabled = false
        // Accessibility
        codeField.accessibilityHint = localized("CodeHint")
        nameField.accessibilityHint = localized("NameHint")
    }
    
    private func populateEditor(from domain: MainCategory) {
        let ui = mapper.toUI(domain)
        selectedCategoryUI = ui
        originalEditingDomain = domain
        codeField.text = ui.code
        nameField.text = ui.name
        descriptionField.text = ui.description
        isActiveSwitch.isOn = ui.isActive
        isCreatingNew = false
        saveButton.isEnabled = true
        deleteButton.isEnabled = true
    }
    
    // Saving
    @objc private func didTapSave() {
        do {
            var ui: MainCategoryUIModel
            if isCreatingNew {
                ui = MainCategoryUIModel(
                    id: nil,
                    code: (codeField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    name: (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    description: (descriptionField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    isActive: isActiveSwitch.isOn
                )
            } else if let currentUI = selectedCategoryUI {
                ui = MainCategoryUIModel(
                    id: currentUI.id,
                    code: (codeField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    name: (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    description: (descriptionField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                    isActive: isActiveSwitch.isOn
                )
            } else {
                showError(localized("NoSelectionToSave"))
                return
            }
            
            // Validation
            if ui.name.isEmpty {
                showError(localized("Validation_NameRequired"))
                return
            }
            if ui.code.isEmpty {
                showError(localized("Validation_CodeRequired"))
                return
            }
            if ui.description.count > 1000 {
                showError(localized("Validation_DescriptionTooLong"))
                return
            }
            // Unique code check
            if repository.existsCode(ui.code, excludingId: ui.id) {
                showError(localized("Validation_CodeUnique"))
                return
            }
            // Map to domain
            let domain = mapper.toDomain(ui)
            var addedDomain: MainCategory?
            
            if isCreatingNew || ui.id == nil {
                addedDomain = try repository.add(domain)
            } else {
                let updated = try repository.update(domain)
                addedDomain = updated
            }
            
            // Refresh UI
            loadData()
            updateKPIs()
            
            if let added = addedDomain {
                if let idx = filteredCategories.firstIndex(where: { $0.id == added.id }) {
                    tableView.selectRow(at: IndexPath(row: idx, section: 0), animated: true, scrollPosition: .middle)
                    populateEditor(from: filteredCategories[idx])
                    selectedCategoryUI = mapper.toUI(filteredCategories[idx])
                    originalEditingDomain = filteredCategories[idx]
                } else {
                    clearEditorNeutral()
                }
                isCreatingNew = false
            } else {
                clearEditorNeutral()
            }
        } catch RepositoryError.duplicateCode {
            showError(localized("Validation_CodeUnique"))
        } catch {
            showError(localized("SaveError"))
            print("SaveError: \(error)")
        }
    }
    
    @objc private func didTapNew() {
        // Prepare editor for new entry
        isCreatingNew = true
        selectedCategoryUI = MainCategoryUIModel(id: nil, code: "", name: "", description: "", isActive: true)
        codeField.text = ""
        nameField.text = ""
        descriptionField.text = ""
        isActiveSwitch.isOn = true
        saveButton.isEnabled = true
        deleteButton.isEnabled = false
        // Focus to code field
        codeField.becomeFirstResponder()
    }
    
    @objc private func didTapDelete() {
        guard let editingUI = selectedCategoryUI, let id = editingUI.id ?? originalEditingDomain?.id ?? nil else {
            showError(localized("NoSelectionToDelete"))
            return
        }
        let alert = UIAlertController(title: localized("Confirm"), message: localized("DeleteConfirmation"), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: localized("Cancel"), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: localized("Delete"), style: .destructive, handler: { _ in
            do {
                try self.repository.delete(id)
                self.allCategories.removeAll { $0.id == id }
                self.loadData()
                self.updateKPIs()
                self.clearEditorNeutral()
            } catch {
                self.showError(self.localized("DeleteError"))
                print("DeleteError: \(error)")
            }
        }))
        present(alert, animated: true, completion: nil)
    }
    
    @objc private func didTapCancel() {
        if isCreatingNew {
            clearEditorNeutral()
        } else if let original = originalEditingDomain {
            populateEditor(from: original)
        } else {
            clearEditorNeutral()
        }
    }
    
    // Table View
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredCategories.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let domain = filteredCategories[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "CategoryCell", for: indexPath)
        cell.textLabel?.text = "\(domain.code) - \(domain.name)"
        cell.accessibilityLabel = "CategoryRow_\(domain.code)"
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let domain = filteredCategories[indexPath.row]
        populateEditor(from: domain)
        selectedCategoryUI = mapper.toUI(domain)
        originalEditingDomain = domain
        isCreatingNew = false
        saveButton.isEnabled = true
        deleteButton.isEnabled = true
        // Move focus to first field
        nameField.becomeFirstResponder()
    }
    
    // Search Bar
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        applyFilter(query: searchText)
    }
    
    private func applyFilter(query: String) {
        if query.isEmpty {
            filteredCategories = allCategories
        } else {
            let q = query.lowercased()
            filteredCategories = allCategories.filter { $0.name.lowercased().contains(q) || $0.code.lowercased().contains(q) }
        }
        tableView.reloadData()
        updateKPIs()
    }
    
    // Alerts
    private func showError(_ message: String) {
        let alert = UIAlertController(title: localized("Error"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: localized("OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // For compatibility with QA feedback
    private func localized(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
}