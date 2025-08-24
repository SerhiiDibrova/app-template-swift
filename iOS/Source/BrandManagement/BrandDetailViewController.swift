package BrandManagement
import UIKit

class BrandDetailViewController: UIViewController {
    
    private let repository: BrandRepositoryProtocol
    
    var onBrandSaved: ((BrandEntity) -> Void)?
    var onBrandUpdated: ((BrandEntity) -> Void)?
    var onBrandDeleted: ((BrandEntity) -> Void)?
    var onBrandCleared: (() -> Void)?
    
    private var currentEntity: BrandEntity?
    private var brandUIModel: BrandUIModel?
    
    private let brandCodeTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = NSLocalizedString("BrandCodePlaceholder", comment: "")
        tf.accessibilityIdentifier = "BrandCodeTextField"
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let brandNameTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = NSLocalizedString("BrandNamePlaceholder", comment: "")
        tf.accessibilityIdentifier = "BrandNameTextField"
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let descriptionTextView: UITextView = {
        let tv = UITextView()
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.layer.borderWidth = 1.0
        tv.layer.cornerRadius = 8
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.isScrollEnabled = true
        return tv
    }()
    
    private let activeSwitch: UISwitch = {
        let sw = UISwitch()
        sw.translatesAutoresizingMaskIntoConstraints = false
        return sw
    }()
    
    private lazy var activeLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = NSLocalizedString("Active", comment: "")
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    private let saveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Save", comment: ""), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityIdentifier = "SaveButton"
        return btn
    }()
    
    private let updateButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Update", comment: ""), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityIdentifier = "UpdateButton"
        return btn
    }()
    
    private let deleteButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Delete", comment: ""), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityIdentifier = "DeleteButton"
        return btn
    }()
    
    private let clearButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Clear", comment: ""), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.accessibilityIdentifier = "ClearButton"
        return btn
    }()
    
    init(repository: BrandRepositoryProtocol) {
        self.repository = repository
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindActions()
        view.accessibilityElements = [brandCodeTextField, brandNameTextField, descriptionTextView, activeSwitch, saveButton, updateButton, deleteButton, clearButton]
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        let activeStack = UIStackView(arrangedSubviews: [activeLabel, activeSwitch])
        activeStack.axis = .horizontal
        activeStack.spacing = 8
        activeStack.alignment = .center
        activeStack.translatesAutoresizingMaskIntoConstraints = false
        
        let fieldsStack = UIStackView(arrangedSubviews: [
            brandCodeTextField,
            brandNameTextField,
            descriptionTextView,
            activeStack
        ])
        fieldsStack.axis = .vertical
        fieldsStack.spacing = 12
        fieldsStack.translatesAutoresizingMaskIntoConstraints = false
        
        let buttonsStack = UIStackView(arrangedSubviews: [saveButton, updateButton, deleteButton, clearButton])
        buttonsStack.axis = .horizontal
        buttonsStack.spacing = 12
        buttonsStack.alignment = .fill
        buttonsStack.distribution = .fillEqually
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        
        let mainStack = UIStackView(arrangedSubviews: [fieldsStack, buttonsStack])
        mainStack.axis = .vertical
        mainStack.spacing = 20
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
        
        descriptionTextView.heightAnchor.constraint(equalToConstant: 120).isActive = true
    }
    
    private func bindActions() {
        saveButton.addTarget(self, action: #selector(didTapSave), for: .touchUpInside)
        updateButton.addTarget(self, action: #selector(didTapUpdate), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(didTapDelete), for: .touchUpInside)
        clearButton.addTarget(self, action: #selector(didTapClear), for: .touchUpInside)
    }
    
    // MARK: - Actions
    
    @objc private func didTapSave() {
        guard isBrandNameValidAndPrepareCodeIfNeeded() else { return }
        let entity = fillEntity()
        if repository.save(entity) {
            onBrandSaved?(entity)
            showAlert(title: NSLocalizedString("Success", comment: ""), message: NSLocalizedString("BrandSaved", comment: ""))
            clearForm()
        } else {
            showAlert(title: NSLocalizedString("Error", comment: ""), message: NSLocalizedString("BrandSaveFailed", comment: ""))
        }
    }
    
    @objc private func didTapUpdate() {
        guard currentEntity != nil else {
            showAlert(title: NSLocalizedString("Error", comment: ""), message: NSLocalizedString("NoBrandSelected", comment: ""))
            return
        }
        guard isBrandNameValidAndPrepareCodeIfNeeded() else { return }
        let updated = fillEntity()
        if repository.update(updated) {
            onBrandUpdated?(updated)
            showAlert(title: NSLocalizedString("Success", comment: ""), message: NSLocalizedString("BrandUpdated", comment: ""))
        } else {
            showAlert(title: NSLocalizedString("Error", comment: ""), message: NSLocalizedString("BrandUpdateFailed", comment: ""))
        }
    }
    
    @objc private func didTapDelete() {
        guard let entityToDelete = currentEntity ?? fillEntity() as BrandEntity? else {
            showAlert(title: NSLocalizedString("Error", comment: ""), message: NSLocalizedString("NoBrandSelected", comment: ""))
            return
        }
        if repository.delete(entityToDelete) {
            onBrandDeleted?(entityToDelete)
            showAlert(title: NSLocalizedString("Success", comment: ""), message: NSLocalizedString("BrandDeleted", comment: ""))
            clearForm()
        } else {
            showAlert(title: NSLocalizedString("Error", comment: ""), message: NSLocalizedString("BrandDeleteFailed", comment: ""))
        }
    }
    
    @objc private func didTapClear() {
        clearForm()
        onBrandCleared?()
    }
    
    // MARK: - Helpers
    
    private func isBrandNameValidAndPrepareCodeIfNeeded() -> Bool {
        let name = (brandNameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            showAlert(title: NSLocalizedString("ValidationError", comment: ""), message: NSLocalizedString("BrandNameRequired", comment: ""))
            return false
        }
        var code = (brandCodeTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if code.isEmpty {
            code = slugify(name)
            brandCodeTextField.text = code
        }
        if !code.isEmpty {
            let excludingId = currentEntity?.id
            if !repository.isBrandCodeUnique(code, excludingId: excludingId) {
                showAlert(title: NSLocalizedString("ValidationError", comment: ""), message: NSLocalizedString("BrandCodeExists", comment: ""))
                return false
            }
        }
        return true
    }
    
    private func buildUIModelFromUI() -> BrandUIModel {
        let code = (brandCodeTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let name = (brandNameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let description = descriptionTextView.text
        let isActive = activeSwitch.isOn
        return BrandUIModel(code: code, name: name, description: description, isActive: isActive)
    }
    
    private func fillEntity() -> BrandEntity {
        let entity: BrandEntity
        if let current = currentEntity {
            entity = current
        } else {
            entity = BrandEntity()
        }
        let model = brandUIModel ?? buildUIModelFromUI()
        entity.code = model.code
        entity.name = model.name
        entity.description = model.description
        entity.isActive = model.isActive
        currentEntity = entity
        return entity
    }
    
    private func populateFields(from entity: BrandEntity) {
        brandCodeTextField.text = entity.code
        brandNameTextField.text = entity.name
        descriptionTextView.text = entity.description
        activeSwitch.isOn = entity.isActive
        currentEntity = entity
        brandUIModel = BrandUIModel(code: entity.code, name: entity.name, description: entity.description, isActive: entity.isActive)
    }
    
    private func populateFields(from model: BrandUIModel) {
        brandCodeTextField.text = model.code
        brandNameTextField.text = model.name
        descriptionTextView.text = model.description
        activeSwitch.isOn = model.isActive
        brandUIModel = model
        currentEntity = nil
    }
    
    private func clearForm() {
        brandCodeTextField.text = ""
        brandNameTextField.text = ""
        descriptionTextView.text = ""
        activeSwitch.isOn = true
        currentEntity = nil
        brandUIModel = nil
    }
    
    private func slugify(_ input: String) -> String {
        let lower = input.lowercased()
        let pattern = "[^a-z0-9]+"
        var slug = lower.replacingOccurrences(of: pattern, with: "-", options: .regularExpression)
        slug = slug.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        while slug.contains("--") {
            slug = slug.replacingOccurrences(of: "--", with: "-")
        }
        return slug
    }
    
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default) { _ in
            completion?()
        })
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Public API
    
    func configure(with entity: BrandEntity) {
        populateFields(from: entity)
        let model = BrandUIModel(code: entity.code, name: entity.name, description: entity.description, isActive: entity.isActive)
        brandUIModel = model
    }
}