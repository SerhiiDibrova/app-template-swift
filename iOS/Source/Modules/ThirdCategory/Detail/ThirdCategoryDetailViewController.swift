package iOS.Source.Modules.ThirdCategory.Detail

import UIKit

protocol ThirdCategoryDetailDelegate: AnyObject {
    func thirdCategoryDetailViewController(_ controller: ThirdCategoryDetailViewController, didSave item: ThirdCategoryDomain)
    func thirdCategoryDetailViewControllerDidCancel(_ controller: ThirdCategoryDetailViewController)
}

class ThirdCategoryDetailViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate, UITextFieldDelegate, UITextViewDelegate {

    // Dependencies
    private let masterCategoriesRepo: MasterCategoriesRepo
    private let thirdCategoriesRepo: ThirdCategoriesRepo
    private let fillEntityMapper: FillEntityMapper

    weak var delegate: ThirdCategoryDetailDelegate?

    // Mode
    private let editingItem: ThirdCategoryDomain?
    private let isEditMode: Bool

    // Data
    private var masterCategories: [MasterCategoryDomain] = []
    private var selectedMasterCategoryId: String?

    // Hidden field for ID
    private let hiddenIdField = UITextField()

    // UI
    private let scrollView = UIScrollView()
    private let contentView = UIView()

    private let masterCategoryLabel = UILabel()
    private let masterCategoryPicker = UIPickerView()
    private let masterCategoryErrorLabel = UILabel()

    private let nameLabel = UILabel()
    private let nameTextField = UITextField()
    private let nameErrorLabel = UILabel()

    private let descriptionLabel = UILabel()
    private let descriptionTextView = UITextView()

    private let createdDateLabel = UILabel()

    private let errorSummaryLabel = UILabel()

    private let saveButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    // Constants
    private let nameCharacterLimit = 100

    // Init
    init(masterCategoriesRepo: MasterCategoriesRepo,
         thirdCategoriesRepo: ThirdCategoriesRepo,
         fillEntityMapper: FillEntityMapper,
         editingItem: ThirdCategoryDomain? = nil) {
        self.masterCategoriesRepo = masterCategoriesRepo
        self.thirdCategoriesRepo = thirdCategoriesRepo
        self.fillEntityMapper = fillEntityMapper
        self.editingItem = editingItem
        self.isEditMode = editingItem != nil
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .formSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        loadMasterCategoriesAndPrefillIfNeeded()
        configureAccessibility()
    }

    // MARK: - UI Setup

    private func setupUI() {
        // Hidden ID field setup
        hiddenIdField.isHidden = true
        hiddenIdField.accessibilityIdentifier = "ThirdCategoryDetail_HiddenId"
        view.addSubview(hiddenIdField)

        // Scroll setup
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leftAnchor.constraint(equalTo: view.leftAnchor),
            scrollView.rightAnchor.constraint(equalTo: view.rightAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        scrollView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leftAnchor.constraint(equalTo: scrollView.leftAnchor),
            contentView.rightAnchor.constraint(equalTo: scrollView.rightAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        // Stack-based layout
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -20)
        ])

        // Master Category
        masterCategoryLabel.text = NSLocalizedString("Master Category", comment: "Label for Master Category")
        masterCategoryLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        stack.addArrangedSubview(masterCategoryLabel)

        masterCategoryPicker.delegate = self
        masterCategoryPicker.dataSource = self
        masterCategoryPicker.accessibilityIdentifier = "ThirdCategoryDetail_MasterCategoryPicker"
        stack.addArrangedSubview(masterCategoryPicker)
        masterCategoryPicker.heightAnchor.constraint(equalToConstant: 120).isActive = true

        masterCategoryErrorLabel.textColor = .systemRed
        masterCategoryErrorLabel.font = UIFont.systemFont(ofSize: 12)
        masterCategoryErrorLabel.numberOfLines = 0
        masterCategoryErrorLabel.isHidden = true
        masterCategoryErrorLabel.accessibilityIdentifier = "ThirdCategoryDetail_MasterCategoryError"
        stack.addArrangedSubview(masterCategoryErrorLabel)

        // Name
        nameLabel.text = NSLocalizedString("Name", comment: "Label for Third Category name")
        nameLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        stack.addArrangedSubview(nameLabel)

        nameTextField.delegate = self
        nameTextField.borderStyle = .roundedRect
        nameTextField.placeholder = NSLocalizedString("Enter name (max 100 chars)", comment: "Name placeholder")
        nameTextField.accessibilityIdentifier = "ThirdCategoryDetail_NameTextField"
        stack.addArrangedSubview(nameTextField)

        nameErrorLabel.textColor = .systemRed
        nameErrorLabel.font = UIFont.systemFont(ofSize: 12)
        nameErrorLabel.numberOfLines = 0
        nameErrorLabel.isHidden = true
        nameErrorLabel.accessibilityIdentifier = "ThirdCategoryDetail_NameError"
        stack.addArrangedSubview(nameErrorLabel)

        // Description
        descriptionLabel.text = NSLocalizedString("Description", comment: "Label for description")
        descriptionLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        stack.addArrangedSubview(descriptionLabel)

        descriptionTextView.layer.borderColor = UIColor.systemGray4.cgColor
        descriptionTextView.layer.borderWidth = 1.0
        descriptionTextView.layer.cornerRadius = 8
        descriptionTextView.font = UIFont.systemFont(ofSize: 14)
        descriptionTextView.delegate = self
        descriptionTextView.accessibilityIdentifier = "ThirdCategoryDetail_DescriptionTextView"
        stack.addArrangedSubview(descriptionTextView)
        descriptionTextView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        // Created Date (optional)
        createdDateLabel.font = UIFont.systemFont(ofSize: 12)
        createdDateLabel.textColor = .secondaryLabel
        createdDateLabel.isHidden = true
        createdDateLabel.accessibilityIdentifier = "ThirdCategoryDetail_CreatedDate"
        stack.addArrangedSubview(createdDateLabel)

        // Error summary
        errorSummaryLabel.textColor = .systemRed
        errorSummaryLabel.font = UIFont.systemFont(ofSize: 12)
        errorSummaryLabel.numberOfLines = 0
        errorSummaryLabel.isHidden = true
        errorSummaryLabel.accessibilityIdentifier = "ThirdCategoryDetail_ErrorSummary"
        stack.addArrangedSubview(errorSummaryLabel)

        // Buttons
        let buttonStack = UIStackView()
        buttonStack.axis = .horizontal
        buttonStack.spacing = 12
        buttonStack.distribution = .fillEqually
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(buttonStack)

        saveButton.setTitle(NSLocalizedString("Save", comment: "Save button"), for: .normal)
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.accessibilityIdentifier = "ThirdCategoryDetail_SaveButton"
        buttonStack.addArrangedSubview(saveButton)

        cancelButton.setTitle(NSLocalizedString("Cancel", comment: "Cancel button"), for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        cancelButton.accessibilityIdentifier = "ThirdCategoryDetail_CancelButton"
        buttonStack.addArrangedSubview(cancelButton)

        // Title
        self.title = editingItem == nil ? NSLocalizedString("Add Third Category", comment: "Add mode title") : NSLocalizedString("Edit Third Category", comment: "Edit mode title")

        // Pre-fill hidden id for Edit mode
        if let editing = editingItem {
            hiddenIdField.text = editing.id
        }
        // Ensure initial selected state
        selectedMasterCategoryId = nil
    }

    // MARK: - Data Loading

    private func loadMasterCategoriesAndPrefillIfNeeded() {
        masterCategoriesRepo.fetchMasterCategories { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let categories):
                self.masterCategories = categories
                DispatchQueue.main.async {
                    self.masterCategoryPicker.reloadAllComponents()
                    self.preselectMasterCategoryIfNeeded()
                    if self.isEditMode {
                        self.prefillFields()
                    }
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.showErrorAlert(title: NSLocalizedString("Error", comment: "Error title"), message: error.localizedDescription)
                }
            }
        }
    }

    private func preselectMasterCategoryIfNeeded() {
        if isEditMode, let editing = editingItem, let masterId = editing.masterCategoryId {
            if let index = masterCategories.firstIndex(where: { $0.id == masterId }) {
                // +1 due to placeholder at 0
                masterCategoryPicker.selectRow(index + 1, inComponent: 0, animated: false)
                selectedMasterCategoryId = masterId
            }
        } else {
            // None selected by default (placeholder)
            masterCategoryPicker.selectRow(0, inComponent: 0, animated: false)
            selectedMasterCategoryId = nil
        }
    }

    private func prefillFields() {
        guard let item = editingItem else { return }
        nameTextField.text = item.name
        descriptionTextView.text = item.description
        if let created = item.createdDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            createdDateLabel.text = String(format: NSLocalizedString("Created on %@", comment: "Created date format"), formatter.string(from: created))
            createdDateLabel.isHidden = false
        }
        // Master category preselection handled in preselectMasterCategoryIfNeeded
    }

    // MARK: - Actions

    @objc private func saveButtonTapped() {
        clearValidationStates()

        // Validate Master Category
        guard let masterId = selectedMasterCategoryId else {
            masterCategoryErrorLabel.text = NSLocalizedString("Please select a Master Category.", comment: "Master category required")
            masterCategoryErrorLabel.isHidden = false
            return
        }

        // Validate Name
        let name = (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            nameErrorLabel.text = NSLocalizedString("Name cannot be empty.", comment: "Name empty error")
            nameErrorLabel.isHidden = false
            return
        }
        if name.count > nameCharacterLimit {
            nameErrorLabel.text = NSLocalizedString("Name cannot exceed 100 characters.", comment: "Name length error")
            nameErrorLabel.isHidden = false
            return
        }

        // Uniqueness check
        let excludeId = hiddenIdField.text
        thirdCategoriesRepo.isNameUnique(name, inMasterCategory: masterId, excludeId: excludeId) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let isUnique):
                if !isUnique {
                    DispatchQueue.main.async {
                        self.nameErrorLabel.text = NSLocalizedString("A Third Category with this name already exists in the selected Master Category.", comment: "Duplicate name error")
                        self.nameErrorLabel.isHidden = false
                        self.errorSummaryLabel.text = NSLocalizedString("Please fix the errors highlighted above.", comment: "Error summary")
                        self.errorSummaryLabel.isHidden = false
                    }
                    return
                }
                // Proceed to save
                self.performSave(masterCategoryId: masterId, name: name)
            case .failure(let error):
                DispatchQueue.main.async {
                    self.showErrorAlert(title: NSLocalizedString("Error", comment: "Error title"), message: error.localizedDescription)
                }
            }
        }
    }

    private func performSave(masterCategoryId: String, name: String) {
        let description = descriptionTextView.text ?? ""
        let idForDomain = hiddenIdField.text

        // Map UI to domain
        let domain = fillEntityMapper.mapToDomain(name: name,
                                                  description: description,
                                                  masterCategoryId: masterCategoryId,
                                                  id: idForDomain)

        if isEditMode {
            thirdCategoriesRepo.updateThirdCategory(domain) { [weak self] result in
                self?.handleSaveResult(result)
            }
        } else {
            thirdCategoriesRepo.addThirdCategory(domain) { [weak self] result in
                self?.handleSaveResult(result)
            }
        }
    }

    private func handleSaveResult(_ result: Result<Void, Error>) {
        switch result {
        case .success:
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                // Build domain from current UI to pass to delegate
                let domainForDelegate = self.mapCurrentUIToDomain()
                self.delegate?.thirdCategoryDetailViewController(self, didSave: domainForDelegate)

                // Show localized success message before dismissing
                let alert = UIAlertController(title: NSLocalizedString("Success", comment: "Success title"),
                                              message: NSLocalizedString("Third category saved successfully.", comment: "Success message"),
                                              preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default) { _ in
                    self.dismiss(animated: true, completion: nil)
                })
                self.present(alert, animated: true, completion: nil)
            }
        case .failure(let error):
            DispatchQueue.main.async { [weak self] in
                self?.showErrorAlert(title: NSLocalizedString("Save Failed", comment: "Save failed"), message: error.localizedDescription)
            }
        }
    }

    @objc private func cancelButtonTapped() {
        delegate?.thirdCategoryDetailViewControllerDidCancel(self)
        dismiss(animated: true, completion: nil)
    }

    // MARK: - Validation Helpers

    private func clearValidationStates() {
        masterCategoryErrorLabel.isHidden = true
        nameErrorLabel.isHidden = true
        errorSummaryLabel.isHidden = true
    }

    private func showErrorAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }

    private func configureAccessibility() {
        masterCategoryLabel.accessibilityIdentifier = "ThirdCategoryDetail_MasterCategoryLabel"
        nameLabel.accessibilityIdentifier = "ThirdCategoryDetail_NameLabel"
        descriptionLabel.accessibilityIdentifier = "ThirdCategoryDetail_DescriptionLabel"
        createdDateLabel.accessibilityIdentifier = "ThirdCategoryDetail_CreatedDateLabel"
    }

    private func mapCurrentUIToDomain() -> ThirdCategoryDomain {
        let masterId = selectedMasterCategoryId ?? ""
        let id = hiddenIdField.text
        let name = nameTextField.text ?? ""
        let description = descriptionTextView.text ?? ""
        return fillEntityMapper.mapToDomain(name: name,
                                            description: description,
                                            masterCategoryId: masterId,
                                            id: id)
    }

    // MARK: - Picker Data Source / Delegate

    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        // +1 for placeholder
        return max(1, masterCategories.count + 1)
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if row == 0 {
            return NSLocalizedString("Select Master Category", comment: "Placeholder for Master Category picker")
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
        masterCategoryErrorLabel.isHidden = true
    }

    // MARK: - Text Field / Text View Delegates

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        // Enforce 100-character limit
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return true }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        // Show inline error if limit exceeded
        if updatedText.count > nameCharacterLimit {
            nameErrorLabel.text = NSLocalizedString("Name cannot exceed 100 characters.", comment: "Name length error")
            nameErrorLabel.isHidden = false
        } else {
            nameErrorLabel.isHidden = true
        }
        return updatedText.count <= nameCharacterLimit
    }

    // MARK: - Helpers

    private func isEditingMode() -> Bool {
        return isEditMode
    }

}