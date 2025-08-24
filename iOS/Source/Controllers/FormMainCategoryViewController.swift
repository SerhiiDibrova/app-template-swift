import UIKit

class FormMainCategoryViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate, UITextFieldDelegate, UITextViewDelegate {

    // MARK: - Dependencies (Injected by shell)
    var repo: MasterCategoriesRepo!
    var mapper: FillEntityMasterCategory!

    // MARK: - UI Models
    struct UIModel {
        var id: String?
        var name: String
        var description: String
        var isActive: Bool
        var isNew: Bool
    }

    // MARK: - UI Elements (Two-pane)
    private let leftPaneContainer = UIView()
    private let rightPaneContainer = UIView()

    // Left: Search + Master List
    private let searchBar = UISearchBar()
    private let tableView = UITableView()

    // Right: Detail Editor
    private let idLabel = UILabel()
    private let nameLabel = UILabel()
    private let nameField = UITextField()
    private let descriptionLabel = UILabel()
    private let descriptionTextView = UITextView()
    private let activeLabel = UILabel()
    private let activeSwitch = UISwitch()

    // Actions
    private let saveButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)

    // MARK: - Data
    private var allUIItems: [UIModel] = []
    private var filteredUIItems: [UIModel] = []
    private var isFiltering: Bool = false
    private var selectedUI: UIModel?

    // Tracks current mode
    private enum Mode { case create, edit, view }
    private var currentMode: Mode = .view

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadData()
        clearDetailPanel()
        setupNavigation()
        setupLocalization()
        // Accessibility: initial focus will be set when entering create mode
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground

        // Layout: two-pane horizontal split using autolayout
        let mainStack = UIStackView(arrangedSubviews: [leftPaneContainer, rightPaneContainer])
        mainStack.axis = .horizontal
        mainStack.alignment = .fill
        mainStack.distribution = .fill
        mainStack.spacing = 8
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            mainStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            mainStack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        // Left Pane: Search Bar + Table
        leftPaneContainer.translatesAutoresizingMaskIntoConstraints = false
        let leftStack = UIStackView(arrangedSubviews: [searchBar, tableView])
        leftStack.axis = .vertical
        leftStack.spacing = 8
        leftStack.translatesAutoresizingMaskIntoConstraints = false
        leftPaneContainer.addSubview(leftStack)

        leftPaneContainer.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.4).isActive = true

        NSLayoutConstraint.activate([
            leftStack.topAnchor.constraint(equalTo: leftPaneContainer.topAnchor, constant: 8),
            leftStack.leadingAnchor.constraint(equalTo: leftPaneContainer.leadingAnchor, constant: 8),
            leftStack.trailingAnchor.constraint(equalTo: leftPaneContainer.trailingAnchor, constant: -8),
            leftStack.bottomAnchor.constraint(equalTo: leftPaneContainer.bottomAnchor, constant: -8)
        ])

        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = NSLocalizedString("SearchPlaceholder", comment: "Search placeholder")
        searchBar.delegate = self

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.tableFooterView = UIView()
        // Use subtitle style to show Description in the left master list
        // We create cells with style .subtitle in cellForRowAt

        // Right Pane: Detail Editor
        rightPaneContainer.translatesAutoresizingMaskIntoConstraints = false
        let detailStack = UIStackView()
        detailStack.axis = .vertical
        detailStack.spacing = 12
        detailStack.translatesAutoresizingMaskIntoConstraints = false
        rightPaneContainer.addSubview(detailStack)

        // Id
        idLabel.translatesAutoresizingMaskIntoConstraints = false
        idLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        idLabel.textColor = .secondaryLabel

        // Name
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.text = NSLocalizedString("NameLabel", comment: "Name label")
        nameField.translatesAutoresizingMaskIntoConstraints = false
        nameField.borderStyle = .roundedRect
        nameField.delegate = self
        nameField.returnKeyType = .done
        nameField.accessibilityLabel = NSLocalizedString("NameFieldLabel", comment: "Name field accessibility")

        // Description
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        descriptionLabel.text = NSLocalizedString("DescriptionLabel", comment: "Description label")
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        descriptionTextView.layer.borderColor = UIColor.separator.cgColor
        descriptionTextView.layer.borderWidth = 1.0
        descriptionTextView.layer.cornerRadius = 6
        descriptionTextView.font = UIFont.systemFont(ofSize: 14)
        descriptionTextView.delegate = self
        descriptionTextView.isScrollEnabled = true

        // Active
        activeLabel.translatesAutoresizingMaskIntoConstraints = false
        activeLabel.text = NSLocalizedString("ActiveLabel", comment: "Active label")
        activeSwitch.translatesAutoresizingMaskIntoConstraints = false

        // Buttons
        saveButton.setTitle(NSLocalizedString("Save", comment: "Save button"), for: .normal)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        saveButton.addTarget(self, action: #selector(onSaveTapped), for: .touchUpInside)
        saveButton.accessibilityLabel = NSLocalizedString("SaveButtonLabel", comment: "Save button accessibility")

        cancelButton.setTitle(NSLocalizedString("Cancel", comment: "Cancel button"), for: .normal)
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.addTarget(self, action: #selector(onCancelTapped), for: .touchUpInside)
        cancelButton.accessibilityLabel = NSLocalizedString("CancelButtonLabel", comment: "Cancel button accessibility")

        deleteButton.setTitle(NSLocalizedString("Delete", comment: "Delete button"), for: .normal)
        deleteButton.translatesAutoresizingMaskIntoConstraints = false
        deleteButton.addTarget(self, action: #selector(onDeleteTapped), for: .touchUpInside)
        deleteButton.accessibilityLabel = NSLocalizedString("DeleteButtonLabel", comment: "Delete button accessibility")

        // Bottom action cluster
        let buttonStack = UIStackView(arrangedSubviews: [saveButton, cancelButton, deleteButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 12
        buttonStack.distribution = .fillEqually
        buttonStack.translatesAutoresizingMaskIntoConstraints = false

        // Assemble right pane with fields
        let formStack = UIStackView(arrangedSubviews: [
            idLabel,
            nameLabel,
            nameField,
            descriptionLabel,
            descriptionTextView,
            activeLabel,
            activeSwitch
        ])
        formStack.axis = .vertical
        formStack.spacing = 8
        formStack.translatesAutoresizingMaskIntoConstraints = false

        detailStack.addArrangedSubview(formStack)
        detailStack.addArrangedSubview(buttonStack)

        NSLayoutConstraint.activate([
            rightPaneContainer.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.6),
            detailStack.topAnchor.constraint(equalTo: rightPaneContainer.topAnchor, constant: 8),
            detailStack.leadingAnchor.constraint(equalTo: rightPaneContainer.leadingAnchor, constant: 8),
            detailStack.trailingAnchor.constraint(equalTo: rightPaneContainer.trailingAnchor, constant: -8),
            detailStack.bottomAnchor.constraint(equalTo: rightPaneContainer.bottomAnchor, constant: -8),
            nameField.heightAnchor.constraint(equalToConstant: 40),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 120)
        ])

        // Accessibility: focus order hints
        nameField.accessibilityTraits = .keyboardKey
        descriptionTextView.accessibilityTraits = .staticText
        activeSwitch.accessibilityHint = NSLocalizedString("ActiveSwitchHint", comment: "Active switch hint")
    }

    private func setupNavigation() {
        let newItem = UIBarButtonItem(title: NSLocalizedString("New", comment: "New item"), style: .plain, target: self, action: #selector(onNewTapped))
        navigationItem.rightBarButtonItem = newItem
    }

    private func setupLocalization() {
        idLabel.text = NSLocalizedString("IdLabel", comment: "Id label")
        nameLabel.text = NSLocalizedString("NameLabel", comment: "Name label")
        descriptionLabel.text = NSLocalizedString("DescriptionLabel", comment: "Description label")
        activeLabel.text = NSLocalizedString("ActiveLabel", comment: "Active label")
        // Initially delete is hidden until editing an existing item
        deleteButton.isHidden = true
        searchBar.placeholder = NSLocalizedString("SearchPlaceholder", comment: "Search placeholder")
    }

    // MARK: - Data Loading
    private func loadData() {
        let domains = repo.getAll()
        self.allUIItems = domains.compactMap { domain in
            return mapper.mapToUI(domain)
        }
        applyFiltering()
    }

    private func applyFiltering() {
        if let query = searchBar.text, !query.isEmpty {
            let q = query.lowercased()
            filteredUIItems = allUIItems.filter { $0.name.lowercased().contains(q) || $0.description.lowercased().contains(q) }
            isFiltering = true
        } else {
            filteredUIItems = []
            isFiltering = false
        }
        tableView.reloadData()
        // Optional: auto-select first item when data loads
        if filteredUIItems.isEmpty == false && selectedUI == nil {
            populateDetailPanel(with: filteredUIItems.first!)
        } else if isFiltering == false && selectedUI == nil {
            // no selection by default
        }
    }

    // MARK: - Detail Panel
    private func populateDetailPanel(with ui: UIModel) {
        selectedUI = ui
        idLabel.text = ui.id ?? NSLocalizedString("NewId", comment: "New ID")
        nameField.text = ui.name
        descriptionTextView.text = ui.description
        activeSwitch.isOn = ui.isActive

        currentMode = ui.isNew ? .create : .edit
        deleteButton.isHidden = (currentMode == .create)

        DispatchQueue.main.async {
            self.nameField.becomeFirstResponder()
        }
    }

    private func clearDetailPanel() {
        selectedUI = nil
        idLabel.text = NSLocalizedString("NewId", comment: "New ID")
        nameField.text = ""
        descriptionTextView.text = ""
        activeSwitch.isOn = true
        currentMode = .create
        deleteButton.isHidden = true
        DispatchQueue.main.async {
            self.nameField.becomeFirstResponder()
        }
    }

    private func currentUIFromFields() -> UIModel {
        let id = selectedUI?.id
        let name = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let desc = descriptionTextView.text ?? ""
        let isActive = activeSwitch.isOn
        let isNew = (currentMode == .create) || (id == nil)
        return UIModel(id: id, name: name, description: desc, isActive: isActive, isNew: isNew)
    }

    // MARK: - Actions
    @objc private func onNewTapped() {
        clearDetailPanel()
        // Ensure Create mode
        currentMode = .create
        deleteButton.isHidden = true
        // Move focus to Name for quick entry
        DispatchQueue.main.async {
            self.nameField.becomeFirstResponder()
        }
    }

    @objc private func onSaveTapped() {
        guard let nameText = nameField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !nameText.isEmpty else {
            presentAlert(title: NSLocalizedString("ValidationErrorTitle", comment: "Validation error"),
                         message: NSLocalizedString("ErrorValidationNameRequired", comment: "Name is required"))
            return
        }

        let uiToSave = currentUIFromFields()
        let domain = mapper.mapToDomain(uiToSave)
        if currentMode == .create {
            _ = repo.add(domain)
        } else {
            _ = repo.update(domain)
        }
        loadData()
        clearDetailPanel()
    }

    @objc private func onCancelTapped() {
        if currentMode == .create {
            clearDetailPanel()
        } else if let uid = selectedUI {
            populateDetailPanel(with: uid)
        } else {
            clearDetailPanel()
        }
    }

    @objc private func onDeleteTapped() {
        guard let ui = selectedUI, let delId = ui.id else { return }

        let title = NSLocalizedString("DeleteConfirmationTitle", comment: "Delete confirmation title")
        let message = NSLocalizedString("DeleteConfirmationMessage", comment: "Delete confirmation message")
        let yes = NSLocalizedString("Yes", comment: "Yes")
        let no = NSLocalizedString("No", comment: "No")

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: yes, style: .destructive, handler: { _ in
            _ = self.repo.delete(delId)
            self.loadData()
            self.clearDetailPanel()
        }))
        alert.addAction(UIAlertAction(title: no, style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    // MARK: - Table & Search
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isFiltering ? filteredUIItems.count : allUIItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let ui = isFiltering ? filteredUIItems[indexPath.row] : allUIItems[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "MasterCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "MasterCell")
        cell.textLabel?.text = ui.name
        cell.detailTextLabel?.text = ui.description
        cell.accessoryType = .disclosureIndicator
        cell.SelectionStyle = .default
        cell.contentView.accessibilityLabel = "\(ui.name), \(ui.description)"
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let ui = isFiltering ? filteredUIItems[indexPath.row] : allUIItems[indexPath.row]
        onTableSelectionChanged(with: ui)
    }

    private func onTableSelectionChanged(with ui: UIModel) {
        populateDetailPanel(with: ui)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        onSearchTextChanged(searchText)
    }

    // MARK: - Helpers
    private func onSearchTextChanged(_ text: String) {
        applyFiltering()
    }

    private func presentAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    // MARK: - UITextFieldDelegate
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == nameField {
            descriptionTextView.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }

    // MARK: - UIResponder
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if currentMode == .create {
            nameField.becomeFirstResponder()
        }
    }

    // MARK: - Public wiring plan (outline)
    // - Wire this controller into app shell with dependency injection:
    //   - Provide a concrete MasterCategoriesRepo implementation.
    //   - Provide a concrete FillEntityMasterCategory mapper implementation.
    // - Setup navigation: embed in a split view or push/present from shell, respecting shell permissions.
    // - Localization: Localizable.strings must include all keys used here (New, Save, Cancel, Delete, NameLabel, DescriptionLabel, ActiveLabel, IdLabel, SearchPlaceholder, etc.).
    // - Accessibility: ensure labels and hints are set for inputs and actions.
}