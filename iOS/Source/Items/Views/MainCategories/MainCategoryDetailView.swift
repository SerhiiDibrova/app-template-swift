import UIKit

public struct MainCategory {
    public let name: String
    public let code: String
    public let description: String
    public let isActive: Bool
    public let createdDate: Date?
    public let modifiedDate: Date?
    
    public init(name: String,
                code: String,
                description: String,
                isActive: Bool,
                createdDate: Date? = nil,
                modifiedDate: Date? = nil) {
        self.name = name
        self.code = code
        self.description = description
        self.isActive = isActive
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}

public struct MainCategoryViewModel {
    public var name: String
    public var code: String
    public var description: String
    public var isActive: Bool
    public var createdDate: Date?
    public var modifiedDate: Date?
    
    public init(name: String,
                code: String,
                description: String,
                isActive: Bool,
                createdDate: Date? = nil,
                modifiedDate: Date? = nil) {
        self.name = name
        self.code = code
        self.description = description
        self.isActive = isActive
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}

public protocol MainCategoryDetailMapper {
    func domain(from view: MainCategoryDetailView) -> MainCategory?
    func populate(view: MainCategoryDetailView, with model: MainCategoryViewModel)
}

public final class MainCategoryDetailView: UIView {
    
    // MARK: - UI Components
    
    private let nameLabel = UILabel()
    private let nameTextField = UITextField()
    private let nameErrorLabel = UILabel()
    
    private let codeLabel = UILabel()
    private let codeTextField = UITextField()
    private let codeErrorLabel = UILabel()
    
    private let descriptionLabel = UILabel()
    private let descriptionTextView = UITextView()
    private let descriptionErrorLabel = UILabel()
    
    private let isActiveLabel = UILabel()
    private let isActiveSwitch = UISwitch()
    
    private let createdDateTitleLabel = UILabel()
    private let createdDateValueLabel = UILabel()
    private let modifiedDateTitleLabel = UILabel()
    private let modifiedDateValueLabel = UILabel()
    
    private let statusLabel = UILabel()
    private let statusContainer = UIStackView()
    
    private let buttonStack = UIStackView()
    private let saveButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    private let newButton = UIButton(type: .system)
    
    // MARK: - Properties
    
    public var mapper: MainCategoryDetailMapper?
    
    public var onSave: (() -> Void)?
    public var onCancel: (() -> Void)?
    public var onDelete: (() -> Void)?
    public var onNew: (() -> Void)?
    
    public var showNewButton: Bool = false {
        didSet {
            newButton.isHidden = !showNewButton
        }
    }
    
    // Internal storage for date values exposed to mapper
    private var _createdDateValue: Date?
    public var createdDateValue: Date? {
        get { return _createdDateValue }
        set {
            _createdDateValue = newValue
            if let date = newValue {
                createdDateValueLabel.text = dateFormatter.string(from: date)
            } else {
                createdDateValueLabel.text = "—"
            }
        }
    }
    
    private var _modifiedDateValue: Date?
    public var modifiedDateValue: Date? {
        get { return _modifiedDateValue }
        set {
            _modifiedDateValue = newValue
            if let date = newValue {
                modifiedDateValueLabel.text = dateFormatter.string(from: date)
            } else {
                modifiedDateValueLabel.text = "—"
            }
        }
    }
    
    // MARK: - Init
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupLayout()
        configureDefaults()
    }
    
    required public init?(coder: NSCoder) {
        super.init(coder: coder)
        setupViews()
        setupLayout()
        configureDefaults()
    }
    
    // MARK: - Public API
    
    public func bind(viewModel: MainCategoryViewModel) {
        nameTextField.text = viewModel.name
        codeTextField.text = viewModel.code
        descriptionTextView.text = viewModel.description
        isActiveSwitch.isOn = viewModel.isActive
        
        createdDateValue = viewModel.createdDate
        modifiedDateValue = viewModel.modifiedDate
        
        clearValidationMessages()
        updateStatus("Ready")
    }
    
    public func extractDomain() -> MainCategory? {
        return mapper?.domain(from: self)
    }
    
    public func populateFromModel(_ model: MainCategoryViewModel) {
        mapper?.populate(view: self, with: model)
    }
    
    // MARK: - Actions
    
    @objc private func saveTapped() {
        let valid = validateFields()
        if valid {
            onSave?()
            updateStatus("Saved")
        } else {
            updateStatus("Please fix validation errors")
        }
    }
    
    @objc private func cancelTapped() {
        onCancel?()
        updateStatus("Cancelled")
    }
    
    @objc private func deleteTapped() {
        onDelete?()
        updateStatus("Deleted")
    }
    
    @objc private func newTapped() {
        onNew?()
        updateStatus("New action triggered")
    }
    
    // MARK: - Helpers
    
    private func validateFields() -> Bool {
        var isValid = true
        if (nameTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            nameErrorLabel.text = "Name is required."
            isValid = false
        } else {
            nameErrorLabel.text = ""
        }
        if (codeTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            codeErrorLabel.text = "Code is required."
            isValid = false
        } else {
            codeErrorLabel.text = ""
        }
        return isValid
    }
    
    private func clearValidationMessages() {
        nameErrorLabel.text = ""
        codeErrorLabel.text = ""
        descriptionErrorLabel.text = ""
    }
    
    private func updateStatus(_ text: String, color: UIColor = .label) {
        statusLabel.text = text
        statusLabel.textColor = color
    }
    
    // MARK: - UI Setup
    
    private func setupViews() {
        nameLabel.text = "Name"
        nameLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        nameTextField.borderStyle = .roundedRect
        nameTextField.placeholder = "Enter name"
        nameErrorLabel.font = UIFont.systemFont(ofSize: 12)
        nameErrorLabel.textColor = .systemRed
        nameErrorLabel.numberOfLines = 0
        
        codeLabel.text = "Code"
        codeLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        codeTextField.borderStyle = .roundedRect
        codeTextField.placeholder = "Enter code"
        codeErrorLabel.font = UIFont.systemFont(ofSize: 12)
        codeErrorLabel.textColor = .systemRed
        codeErrorLabel.numberOfLines = 0
        
        descriptionLabel.text = "Description"
        descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        descriptionTextView.layer.borderColor = UIColor.systemGray4.cgColor
        descriptionTextView.layer.borderWidth = 1
        descriptionTextView.layer.cornerRadius = 6
        descriptionErrorLabel.font = UIFont.systemFont(ofSize: 12)
        descriptionErrorLabel.textColor = .systemRed
        descriptionErrorLabel.numberOfLines = 0
        
        isActiveLabel.text = "Is Active"
        isActiveLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        
        createdDateTitleLabel.text = "Created"
        createdDateTitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        createdDateValueLabel.text = "—"
        createdDateValueLabel.font = UIFont.systemFont(ofSize: 12)
        modifiedDateTitleLabel.text = "Modified"
        modifiedDateTitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        modifiedDateValueLabel.text = "—"
        modifiedDateValueLabel.font = UIFont.systemFont(ofSize: 12)
        
        statusLabel.text = "Ready"
        statusLabel.font = UIFont.systemFont(ofSize: 12)
        statusLabel.numberOfLines = 0
        statusContainer.axis = .horizontal
        statusContainer.spacing = 8
        statusContainer.alignment = .center
        statusContainer.addArrangedSubview(statusLabel)
        
        saveButton.setTitle("Save", for: .normal)
        cancelButton.setTitle("Cancel", for: .normal)
        deleteButton.setTitle("Delete", for: .normal)
        newButton.setTitle("New", for: .normal)
        
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        newButton.addTarget(self, action: #selector(newTapped), for: .touchUpInside)
        
        buttonStack.axis = .horizontal
        buttonStack.spacing = 12
        buttonStack.alignment = .center
        buttonStack.distribution = .fillEqually
        
        newButton.isHidden = !showNewButton
        newButton.translatesAutoresizingMaskIntoConstraints = false
        
        addSubview(nameLabel)
        addSubview(nameTextField)
        addSubview(nameErrorLabel)
        
        addSubview(codeLabel)
        addSubview(codeTextField)
        addSubview(codeErrorLabel)
        
        addSubview(descriptionLabel)
        addSubview(descriptionTextView)
        addSubview(descriptionErrorLabel)
        
        addSubview(isActiveLabel)
        addSubview(isActiveSwitch)
        
        addSubview(createdDateTitleLabel)
        addSubview(createdDateValueLabel)
        addSubview(modifiedDateTitleLabel)
        addSubview(modifiedDateValueLabel)
        
        addSubview(statusContainer)
        addSubview(statusLabel)
        addSubview(saveButton)
        addSubview(cancelButton)
        addSubview(deleteButton)
        addSubview(newButton)
    }
    
    private func setupLayout() {
        [nameLabel, nameTextField, nameErrorLabel,
         codeLabel, codeTextField, codeErrorLabel,
         descriptionLabel, descriptionTextView, descriptionErrorLabel,
         isActiveLabel, isActiveSwitch,
         createdDateTitleLabel, createdDateValueLabel,
         modifiedDateTitleLabel, modifiedDateValueLabel,
         statusContainer, statusLabel,
         saveButton, cancelButton, deleteButton, newButton].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        
        let fieldStackForName = UIStackView(arrangedSubviews: [nameLabel, nameTextField, nameErrorLabel])
        fieldStackForName.axis = .vertical
        fieldStackForName.spacing = 6
        
        let fieldStackForCode = UIStackView(arrangedSubviews: [codeLabel, codeTextField, codeErrorLabel])
        fieldStackForCode.axis = .vertical
        fieldStackForCode.spacing = 6
        
        let fieldStackForDescription = UIStackView(arrangedSubviews: [descriptionLabel, descriptionTextView, descriptionErrorLabel])
        fieldStackForDescription.axis = .vertical
        fieldStackForDescription.spacing = 6
        
        let activeStack = UIStackView(arrangedSubviews: [isActiveLabel, isActiveSwitch])
        activeStack.axis = .horizontal
        activeStack.spacing = 12
        activeStack.alignment = .center
        
        let createdStack = UIStackView(arrangedSubviews: [createdDateTitleLabel, createdDateValueLabel])
        createdStack.axis = .horizontal
        createdStack.spacing = 8
        let modifiedStack = UIStackView(arrangedSubviews: [modifiedDateTitleLabel, modifiedDateValueLabel])
        modifiedStack.axis = .horizontal
        modifiedStack.spacing = 8
        
        let datesContainer = UIStackView(arrangedSubviews: [createdStack, modifiedStack])
        datesContainer.axis = .vertical
        datesContainer.spacing = 6
        
        let mainStack = UIStackView(arrangedSubviews: [
            fieldStackForName,
            fieldStackForCode,
            fieldStackForDescription,
            activeStack,
            datesContainer,
            statusContainer,
            statusLabel,
            buttonStack
        ])
        mainStack.axis = .vertical
        mainStack.spacing = 12
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(mainStack)
        
        buttonStack.addArrangedSubview(saveButton)
        buttonStack.addArrangedSubview(cancelButton)
        buttonStack.addArrangedSubview(deleteButton)
        buttonStack.addArrangedSubview(newButton)
        
        NSLayoutConstraint.activate([
            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
            mainStack.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor, constant: -12),
            
            newButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    private func configureDefaults() {
        createdDateTitleLabel.font = UIFont.systemFont(ofSize: 12)
        modifiedDateTitleLabel.font = UIFont.systemFont(ofSize: 12)
        createdDateValueLabel.font = UIFont.systemFont(ofSize: 12)
        modifiedDateValueLabel.font = UIFont.systemFont(ofSize: 12)
        
        nameLabel.font = UIFont.systemFont(ofSize: 14)
        codeLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        isActiveLabel.font = UIFont.systemFont(ofSize: 14)
        
        nameErrorLabel.numberOfLines = 0
        codeErrorLabel.numberOfLines = 0
        descriptionErrorLabel.numberOfLines = 0
    }
    
    private var dateFormatter: DateFormatter {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }
}

// Expose internal fields needed by the mapper via computed properties
extension MainCategoryDetailView {
    public var nameValue: String { return nameTextField.text ?? "" }
    public var codeValue: String { return codeTextField.text ?? "" }
    public var descriptionValue: String { return descriptionTextView.text ?? "" }
    public var isActiveValue: Bool { return isActiveSwitch.isOn }
}