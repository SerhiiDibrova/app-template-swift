package com.example.app
import UIKit
import Combine

// Localization helper
final class LocalizationManager {
    static func localized(_ key: String) -> String {
        NSLocalizedString(key, comment: "")
    }
}

// Domain models
struct MasterCategory {
    let id: String
    let name: String
}

struct SecondCategory {
    var id: String?
    var masterCategoryId: String
    var name: String
    var code: String?
    var description: String?
}

// UI model and mapper
struct SecondCategoryUIModel {
    var id: String?
    var masterCategoryId: String
    var name: String
    var code: String?
    var description: String?
}

protocol FillEntityMapper {
    func toUI(domain: SecondCategory) -> SecondCategoryUIModel
    func toDomain(ui: SecondCategoryUIModel) -> SecondCategory
}

final class DefaultFillEntityMapper: FillEntityMapper {
    func toUI(domain: SecondCategory) -> SecondCategoryUIModel {
        return SecondCategoryUIModel(
            id: domain.id,
            masterCategoryId: domain.masterCategoryId,
            name: domain.name,
            code: domain.code,
            description: domain.description
        )
    }

    func toDomain(ui: SecondCategoryUIModel) -> SecondCategory {
        SecondCategory(
            id: ui.id,
            masterCategoryId: ui.masterCategoryId,
            name: ui.name,
            code: ui.code,
            description: ui.description
        )
    }
}

// Repositories
protocol MasterCategoryRepoProtocol {
    func fetchMasterCategories() -> AnyPublisher<[MasterCategory], Error>
}

protocol SecondCategoryRepoProtocol {
    func fetchSecondCategories(masterCategoryId: String?) -> AnyPublisher<[SecondCategory], Error>
    func save(_ category: SecondCategory) -> AnyPublisher<SecondCategory, Error>
    func delete(_ id: String) -> AnyPublisher<Void, Error>
}

// In-memory repositories for prototyping
final class InMemoryMasterCategoryRepo: MasterCategoryRepoProtocol {
    private var data: [MasterCategory] = [
        MasterCategory(id: "mc1", name: "Electronics"),
        MasterCategory(id: "mc2", name: "Home & Kitchen"),
        MasterCategory(id: "mc3", name: "Sports")
    ]
    func fetchMasterCategories() -> AnyPublisher<[MasterCategory], Error> {
        Just(data)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

final class InMemorySecondCategoryRepo: SecondCategoryRepoProtocol {
    private var data: [SecondCategory] = [
        SecondCategory(id: UUID().uuidString, masterCategoryId: "mc1", name: "Smartphones", code: "SP", description: "Phones with smart capabilities"),
        SecondCategory(id: UUID().uuidString, masterCategoryId: "mc1", name: "Laptops", code: "LP", description: "Portable computers"),
        SecondCategory(id: UUID().uuidString, masterCategoryId: "mc2", name: "Bakeware", code: "BW", description: nil)
    ]
    func fetchSecondCategories(masterCategoryId: String?) -> AnyPublisher<[SecondCategory], Error> {
        let list = data.filter { masterCategoryId == nil || $0.masterCategoryId == masterCategoryId }
        return Just(list)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(180), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    func save(_ category: SecondCategory) -> AnyPublisher<SecondCategory, Error> {
        var updated = category
        if let id = updated.id {
            if let idx = data.firstIndex(where: { $0.id == id }) {
                data[idx] = updated
            } else {
                data.append(updated)
            }
        } else {
            updated.id = UUID().uuidString
            data.append(updated)
        }
        return Just(updated)
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    func delete(_ id: String) -> AnyPublisher<Void, Error> {
        data.removeAll { $0.id == id }
        return Just(())
            .setFailureType(to: Error.self)
            .delay(for: .milliseconds(150), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}

// View Controller
final class FormSecondCategoryViewController: UIViewController {

    // Dependencies
    private let masterRepo: MasterCategoryRepoProtocol
    private let secondRepo: SecondCategoryRepoProtocol
    private let mapper: FillEntityMapper

    // Data
    private var masterCategories: [MasterCategory] = []
    private var secondCategories: [SecondCategory] = []
    private var filteredSecondCategories: [SecondCategory] = []
    private var selectedSecondCategory: SecondCategory?
    private var lastSelectedDomain: SecondCategory?

    private var cancellables = Set<AnyCancellable>()

    // UI
    private let activityIndicator = UIActivityIndicatorView(style: .large)

    // Left panel
    private let leftTitleLabel = UILabel()
    private let masterFilterPicker = UIPickerView()
    private let searchLabel = UILabel()
    private let searchTextField = UITextField()

    // Right panel toolbar
    private let addButton = UIButton(type: .system)
    private let editButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)

    // Right panel grid
    private let tableView = UITableView()

    // Detail panel
    private let detailPanelTitleLabel = UILabel()
    private let detailMasterLabel = UILabel()
    private let detailMasterPicker = UIPickerView()
    private let detailNameLabel = UILabel()
    private let detailNameTextField = UITextField()
    private let detailCodeLabel = UILabel()
    private let detailCodeTextField = UITextField()
    private let detailDescriptionLabel = UILabel()
    private let detailDescriptionTextView = UITextView()
    private let saveButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let validationLabel = UILabel()

    // State
    private var isInEditMode = false

    // UI helpers
    private var leftStack: UIStackView!
    private var rightStack: UIStackView!

    // Init
    init(
        masterRepo: MasterCategoryRepoProtocol = InMemoryMasterCategoryRepo(),
        secondRepo: SecondCategoryRepoProtocol = InMemorySecondCategoryRepo(),
        mapper: FillEntityMapper = DefaultFillEntityMapper()
    ) {
        self.masterRepo = masterRepo
        self.secondRepo = secondRepo
        self.mapper = mapper
        super.init(nibName: nil, bundle: nil)
        self.title = LocalizationManager.localized("SecondCategory")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadMasterCategories()
        loadSecondCategories(masterCategoryId: nil)
        configureBindings()
        clearDetailFields()
        updateSaveButtonState()
        tableView.deselectAllRows()
    }

    // UI Setup
    private func setupUI() {
        // Activity indicator
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        // Left panel
        leftTitleLabel.text = LocalizationManager.localized("Filters")
        leftTitleLabel.font = UIFont.boldSystemFont(ofSize: 16)

        searchLabel.text = LocalizationManager.localized("Search")
        searchLabel.font = UIFont.systemFont(ofSize: 14)

        searchTextField.borderStyle = .roundedRect
        searchTextField.placeholder = LocalizationManager.localized("SearchHint")
        searchTextField.addTarget(self, action: #selector(searchTextChanged), for: .editingChanged)

        masterFilterPicker.dataSource = self
        masterFilterPicker.delegate = self

        detailMasterPicker.dataSource = self
        detailMasterPicker.delegate = self

        leftStack = UIStackView(arrangedSubviews: [
            leftTitleLabel,
            masterFilterPicker,
            searchLabel,
            searchTextField
        ])
        leftStack.axis = .vertical
        leftStack.spacing = 8
        leftStack.translatesAutoresizingMaskIntoConstraints = false

        let leftContainer = UIView()
        leftContainer.addSubview(leftStack)
        leftStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            leftStack.topAnchor.constraint(equalTo: leftContainer.topAnchor, constant: 8),
            leftStack.leadingAnchor.constraint(equalTo: leftContainer.leadingAnchor, constant: 8),
            leftStack.trailingAnchor.constraint(equalTo: leftContainer.trailingAnchor, constant: -8),
            leftStack.bottomAnchor.constraint(equalTo: leftContainer.bottomAnchor, constant: -8)
        ])

        // Right panel
        rightStack = UIStackView()
        rightStack.axis = .vertical
        rightStack.spacing = 8
        rightStack.translatesAutoresizingMaskIntoConstraints = false

        // Toolbar
        let toolbar = UIStackView(arrangedSubviews: [addButton, editButton, deleteButton, refreshButton])
        toolbar.axis = .horizontal
        toolbar.spacing = 8
        toolbar.distribution = .fillEqually

        addButton.setTitle(LocalizationManager.localized("Add"), for: .normal)
        editButton.setTitle(LocalizationManager.localized("Edit"), for: .normal)
        deleteButton.setTitle(LocalizationManager.localized("Delete"), for: .normal)
        refreshButton.setTitle(LocalizationManager.localized("Refresh"), for: .normal)

        addButton.addTarget(self, action: #selector(addButtonTapped), for: .touchUpInside)
        editButton.addTarget(self, action: #selector(editButtonTapped), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(deleteButtonTapped), for: .touchUpInside)
        refreshButton.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)

        // Table
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.tableFooterView = UIView()

        // Double-tap gesture for edit
        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(handleTableDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        tableView.addGestureRecognizer(doubleTap)

        // Detail panel
        detailPanelTitleLabel.text = LocalizationManager.localized("Details")
        detailPanelTitleLabel.font = UIFont.boldSystemFont(ofSize: 16)

        detailMasterLabel.text = LocalizationManager.localized("MasterCategory")
        detailNameLabel.text = LocalizationManager.localized("Name")
        detailCodeLabel.text = LocalizationManager.localized("Code")
        detailDescriptionLabel.text = LocalizationManager.localized("Description")

        detailNameTextField.borderStyle = .roundedRect
        detailCodeTextField.borderStyle = .roundedRect
        detailDescriptionTextView.layer.borderColor = UIColor.systemGray4.cgColor
        detailDescriptionTextView.layer.borderWidth = 1.0
        detailDescriptionTextView.layer.cornerRadius = 6.0

        saveButton.setTitle(LocalizationManager.localized("Save"), for: .normal)
        cancelButton.setTitle(LocalizationManager.localized("Cancel"), for: .normal)

        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)

        let detailTopRow = UIStackView(arrangedSubviews: [
            detailMasterLabel,
            detailMasterPicker
        ])
        detailTopRow.axis = .vertical
        detailTopRow.spacing = 6

        let nameRow = UIStackView(arrangedSubviews: [detailNameLabel, detailNameTextField])
        nameRow.axis = .vertical
        nameRow.spacing = 6

        let codeRow = UIStackView(arrangedSubviews: [detailCodeLabel, detailCodeTextField])
        codeRow.axis = .vertical
        codeRow.spacing = 6

        let descriptionRow = UIStackView(arrangedSubviews: [detailDescriptionLabel, detailDescriptionTextView])
        descriptionRow.axis = .vertical
        descriptionRow.spacing = 6

        let saveCancelRow = UIStackView(arrangedSubviews: [saveButton, cancelButton])
        saveCancelRow.axis = .horizontal
        saveCancelRow.spacing = 8
        saveCancelRow.distribution = .fillEqually

        validationLabel.textColor = .systemRed
        validationLabel.font = UIFont.systemFont(ofSize: 12)
        validationLabel.numberOfLines = 0

        let detailStack = UIStackView(arrangedSubviews: [
            detailPanelTitleLabel,
            detailTopRow,
            nameRow,
            codeRow,
            descriptionRow,
            validationLabel,
            saveCancelRow
        ])
        detailStack.axis = .vertical
        detailStack.spacing = 8
        detailStack.translatesAutoresizingMaskIntoConstraints = false

        let detailContainer = UIView()
        detailContainer.addSubview(detailStack)
        detailStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            detailStack.topAnchor.constraint(equalTo: detailContainer.topAnchor, constant: 8),
            detailStack.leadingAnchor.constraint(equalTo: detailContainer.leadingAnchor, constant: 8),
            detailStack.trailingAnchor.constraint(equalTo: detailContainer.trailingAnchor, constant: -8),
            detailStack.bottomAnchor.constraint(equalTo: detailContainer.bottomAnchor, constant: -8)
        ])

        // Right panel assembly
        let rightPanel = UIStackView(arrangedSubviews: [toolbar, tableView, detailContainer])
        rightPanel.axis = .vertical
        rightPanel.spacing = 8
        rightPanel.translatesAutoresizingMaskIntoConstraints = false

        // Top-level split
        let topStack = UIStackView(arrangedSubviews: [leftContainer, rightPanel])
        topStack.axis = .horizontal
        topStack.spacing = 12
        topStack.alignment = .fill
        topStack.distribution = .fillEqually
        topStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(topStack)

        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            topStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            topStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            topStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8)
        ])
    }

    // Bindings
    private func configureBindings() {
        // Localization for placeholder texts if needed
        if searchTextField.placeholder == nil || searchTextField.placeholder!.isEmpty {
            searchTextField.placeholder = LocalizationManager.localized("SearchHint")
        }
    }

    // Data loading
    private func loadMasterCategories() {
        activityIndicator.startAnimating()
        masterRepo.fetchMasterCategories()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.activityIndicator.stopAnimating()
                if case .failure(let error) = completion {
                    print("Error loading master categories: \(error)")
                }
            } receiveValue: { [weak self] masters in
                self?.masterCategories = masters
                self?.masterFilterPicker.reloadAllComponents()
                self?.detailMasterPicker.reloadAllComponents()
                self?.updateMasterPickerSelectionsIfNeeded()
            }
            .store(in: &cancellables)
    }

    private func updateMasterPickerSelectionsIfNeeded() {
        // Ensure pickers have a selection if available
        if masterCategories.count > 0 {
            masterFilterPicker.selectRow(0, inComponent: 0, animated: false)
            detailMasterPicker.selectRow(0, inComponent: 0, animated: false)
        }
    }

    private func loadSecondCategories(masterCategoryId: String?, completion: (() -> Void)? = nil) {
        activityIndicator.startAnimating()
        secondRepo.fetchSecondCategories(masterCategoryId: masterCategoryId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.activityIndicator.stopAnimating()
                if case .failure(let error) = completion {
                    print("Error loading second categories: \(error)")
                }
            } receiveValue: { [weak self] items in
                self?.secondCategories = items
                self?.applyFilters()
                completion?()
            }
            .store(in: &cancellables)
    }

    // Filtering and grid
    private func applyFilters() {
        // Master filter
        let masterIndex = masterFilterPicker.selectedRow(inComponent: 0)
        let masterId = masterCategories.indices.contains(masterIndex) ? masterCategories[masterIndex].id : nil
        let query = searchTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        filteredSecondCategories = secondCategories.filter { sc in
            let matchesMaster = masterId == nil || sc.masterCategoryId == masterId
            let matchesQuery = query.isEmpty || sc.name.localizedCaseInsensitiveContains(query) || (sc.code?.localizedCaseInsensitiveContains(query) ?? false)
            return matchesMaster && matchesQuery
        }
        tableView.reloadData()
        if filteredSecondCategories.isEmpty {
            selectedSecondCategory = nil
            clearDetailFields()
        } else {
            // Do not auto-select, keep current selection if still present
        }
    }

    private func refreshDataAndReselectIfNeeded() {
        // Reload from repo using current master filter
        let masterIndex = masterFilterPicker.selectedRow(inComponent: 0)
        let masterId = masterCategories.indices.contains(masterIndex) ? masterCategories[masterIndex].id : nil
        loadSecondCategories(masterCategoryId: masterId)
    }

    // Detail panel helpers
    private func clearDetailFields() {
        if masterCategories.isEmpty == false {
            detailMasterPicker.selectRow(0, inComponent: 0, animated: false)
        }
        detailNameTextField.text = ""
        detailCodeTextField.text = ""
        detailDescriptionTextView.text = ""
        validationLabel.text = ""
        isInEditMode = false
        updateSaveButtonState()
        lastSelectedDomain = selectedSecondCategory
        // Do not change selectedSecondCategory here to preserve grid selection context
    }

    private func populateDetailFields(from domain: SecondCategory) {
        // pick master category
        if let idx = masterCategories.firstIndex(where: { $0.id == domain.masterCategoryId }) {
            detailMasterPicker.selectRow(idx, inComponent: 0, animated: false)
        }
        detailNameTextField.text = domain.name
        detailCodeTextField.text = domain.code ?? ""
        detailDescriptionTextView.text = domain.description ?? ""
        validationLabel.text = ""
        isInEditMode = true
        updateSaveButtonState()
        selectedSecondCategory = domain
    }

    private func updateSaveButtonState() {
        let masterIndex = detailMasterPicker.selectedRow(inComponent: 0)
        let masterId = masterCategories.indices.contains(masterIndex) ? masterCategories[masterIndex].id : nil
        let nameText = detailNameTextField.text ?? ""
        let enable = (masterId != nil) && !nameText.trimmingCharacters(in: .whitespaces).isEmpty
        saveButton.isEnabled = enable && masterCategories.count > 0
        if enable {
            validationLabel.text = ""
        } else {
            validationLabel.text = LocalizationManager.localized("ValidationMissingFields")
        }
    }

    // Actions
    @objc private func searchTextChanged() {
        // Debounce via simple delay
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(applyFiltersDelayed), object: nil)
        perform(#selector(applyFiltersDelayed), with: nil, afterDelay: 0.25)
    }

    @objc private func applyFiltersDelayed() {
        applyFilters()
    }

    @objc private func addButtonTapped() {
        // Clear detail for new
        selectedSecondCategory = nil
        clearDetailFields()
        // Pre-select first master category if available
        if masterCategories.count > 0 {
            detailMasterPicker.selectRow(0, inComponent: 0, animated: true)
        }
        // Ensure name field is empty and ready
        detailNameTextField.becomeFirstResponder()
    }

    @objc private func editButtonTapped() {
        guard let selected = selectedSecondCategory else { return }
        populateDetailFields(from: selected)
    }

    @objc private func deleteButtonTapped() {
        guard let selected = selectedSecondCategory else { return }
        let alert = UIAlertController(title: LocalizationManager.localized("DeletePrompt"), message: "", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: LocalizationManager.localized("Cancel"), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: LocalizationManager.localized("Yes"), style: .destructive, handler: { [weak self] _ in
            self?.performDelete(selected)
        }))
        present(alert, animated: true, completion: nil)
    }

    private func performDelete(_ domain: SecondCategory) {
        guard let id = domain.id else { return }
        activityIndicator.startAnimating()
        secondRepo.delete(id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.activityIndicator.stopAnimating()
                if case .failure(let error) = completion {
                    print("Delete error: \(error)")
                }
            } receiveValue: { [weak self] _ in
                self?.validationLabel.text = LocalizationManager.localized("DeleteSuccess")
                self?.selectedSecondCategory = nil
                self?.clearDetailFields()
                self?.loadSecondCategories(masterCategoryId: domain.masterCategoryId)
            }
            .store(in: &cancellables)
    }

    @objc private func refreshButtonTapped() {
        refreshDataAndReselectIfNeeded()
    }

    @objc private func saveButtonTapped() {
        // Build UI model
        let masterIndex = detailMasterPicker.selectedRow(inComponent: 0)
        guard masterCategories.indices.contains(masterIndex) else { return }
        let masterId = masterCategories[masterIndex].id

        let ui = SecondCategoryUIModel(
            id: selectedSecondCategory?.id,
            masterCategoryId: masterId ?? "",
            name: detailNameTextField.text ?? "",
            code: detailCodeTextField.text,
            description: detailDescriptionTextView.text
        )
        // Validation
        if (masterId == nil) || ui.name.trimmingCharacters(in: .whitespaces).isEmpty {
            validationLabel.text = LocalizationManager.localized("ValidationMissingFields")
            return
        }

        // Uniqueness check
        let isUpdate = ui.id != nil
        if !isUpdate {
            let exists = secondCategories.contains { $0.masterCategoryId == ui.masterCategoryId && $0.name.compare(ui.name, options: [.caseInsensitive]) == .orderedSame }
            if exists {
                validationLabel.text = LocalizationManager.localized("ValidationNameExists")
                return
            }
        }

        let domain = mapper.toDomain(ui: ui)

        activityIndicator.startAnimating()
        secondRepo.save(domain)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.activityIndicator.stopAnimating()
                if case .failure(let error) = completion {
                    print("Save error: \(error)")
                }
            } receiveValue: { [weak self] saved in
                self?.validationLabel.text = LocalizationManager.localized("SaveSuccess")
                self?.selectedSecondCategory = saved
                self?.loadSecondCategories(masterCategoryId: saved.masterCategoryId) { [weak self] in
                    self?.applyFilters()
                    self?.selectRowInTable(for: saved.id)
                }
            }
            .store(in: &cancellables)
    }

    private func selectRowInTable(for id: String?) {
        guard let id = id else { return }
        if let index = filteredSecondCategories.firstIndex(where: { $0.id == id }) {
            let indexPath = IndexPath(row: index, section: 0)
            tableView.selectRow(at: indexPath, animated: true, scrollPosition: .middle)
            selectedSecondCategory = filteredSecondCategories[index]
            populateDetailFields(from: filteredSecondCategories[index])
        }
    }

    @objc private func handleTableDoubleTap(_ gesture: UITapGestureRecognizer) {
        let point = gesture.location(in: tableView)
        if let indexPath = tableView.indexPathForRow(at: point) {
            let item = filteredSecondCategories[indexPath.row]
            selectedSecondCategory = item
            populateDetailFields(from: item)
        }
    }

    // Table selection
    private func selectDomainAtIndex(_ index: Int) {
        guard filteredSecondCategories.indices.contains(index) else { return }
        let domain = filteredSecondCategories[index]
        selectedSecondCategory = domain
        populateDetailFields(from: domain)
        lastSelectedDomain = domain
    }
}

// UITableViewDataSource
extension FormSecondCategoryViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filteredSecondCategories.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let item = filteredSecondCategories[indexPath.row]
        let ui = mapper.toUI(domain: item)
        let masterName = masterCategories.first(where: { $0.id == ui.masterCategoryId })?.name ?? ui.masterCategoryId
        cell.textLabel?.text = "\(ui.name) | \(masterName)"
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectDomainAtIndex(indexPath.row)
    }
}

// UIPickerViewDataSource and Delegate
extension FormSecondCategoryViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    // We use same picker for both left filter and detail master picker
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == masterFilterPicker || pickerView == detailMasterPicker {
            return masterCategories.count
        }
        return 0
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if masterCategories.indices.contains(row) {
            return masterCategories[row].name
        }
        return LocalizationManager.localized("Unknown")
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == masterFilterPicker {
            // when master filter changes, reload grid with new filter
            applyFilters()
        } else if pickerView == detailMasterPicker {
            updateSaveButtonState()
        }
    }
}

// Localized strings keys fallback
extension LocalizationManager {
    // A small helper to avoid missing key crash in runtime
    static func localizedSafe(_ key: String) -> String {
        localized(key)
    }
}

// Usage example (in AppDelegate or SceneDelegate, not part of this file):
// let vc = FormSecondCategoryViewController()
// window.rootViewController = UINavigationController(rootViewController: vc)