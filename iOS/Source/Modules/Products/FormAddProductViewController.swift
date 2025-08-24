package FormAddProductViewController
import UIKit
import Combine

class FormAddProductViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate, UITextFieldDelegate, UITextViewDelegate {

    // MARK: - Nested Domain Types
    struct MasterCategory { let id: String; let name: String }
    struct ThirdCategory { let id: String; let name: String }
    struct Vendor { let id: String; let name: String }

    struct UIProductState {
        let name: String
        let code: String?
        let description: String?
        let masterCategoryId: String?
        let subCategoryId: String?
        let vendorId: String?
        let cost: Double
        let price: Double
    }

    struct DomainProduct {
        let name: String
        let code: String?
        let description: String?
        let masterCategoryId: String?
        let subCategoryId: String?
        let vendorId: String?
        let cost: Double
        let price: Double
    }

    // MARK: - Dependencies
    private let container: DependencyContainer
    private let viewModel: FormAddProductViewModel
    private let productMapper: ProductMapper

    private var cancellables = Set<AnyCancellable>()

    // MARK: - UI

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()

    private let nameLabel = UILabel()
    private let nameTextField = UITextField()

    private let codeLabel = UILabel()
    private let codeTextField = UITextField()

    private let descriptionLabel = UILabel()
    private let descriptionTextView = UITextView()

    private let masterCategoryLabel = UILabel()
    private let masterCategoryPicker = UIPickerView()

    private let subCategoryLabel = UILabel()
    private let subCategoryPicker = UIPickerView()

    private let vendorLabel = UILabel()
    private let vendorPicker = UIPickerView()

    private let costLabel = UILabel()
    private let costTextField = UITextField()

    private let priceLabel = UILabel()
    private let priceTextField = UITextField()

    private let validationLabel = UILabel()

    private let buttonStackView = UIStackView()
    private let saveButton = UIButton(type: .system)
    private let resetButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    // Data
    private var masterCategories: [MasterCategory] = []
    private var subCategories: [ThirdCategory] = []
    private var vendors: [Vendor] = []

    // Selections
    private var selectedMasterIndex: Int? {
        didSet {
            if let idx = selectedMasterIndex, idx > 0, idx < masterCategories.count {
                let master = masterCategories[idx]
                viewModel.setSelectedMasterCategoryId(master.id)
                loadThirdCategories(forMasterId: master.id)
            } else {
                subCategories = []
                subCategoryPicker.reloadAllComponents()
                selectedSubIndex = nil
            }
        }
    }

    private var selectedSubIndex: Int? {
        didSet {
            if let idx = selectedSubIndex, idx > 0, idx < subCategories.count {
                let sub = subCategories[idx]
                viewModel.setSelectedSubCategoryId(sub.id)
            } else {
                viewModel.setSelectedSubCategoryId(nil)
            }
        }
    }

    private var selectedVendorIndex: Int? {
        didSet {
            if let idx = selectedVendorIndex, idx > 0, idx < vendors.count {
                let vendor = vendors[idx]
                viewModel.setSelectedVendorId(vendor.id)
            } else {
                viewModel.setSelectedVendorId(nil)
            }
        }
    }

    // MARK: - Init

    init(container: DependencyContainer, viewModel: FormAddProductViewModel? = nil) {
        self.container = container
        self.viewModel = viewModel ?? container.resolve(FormAddProductViewModel.self)
        self.productMapper = container.resolve(ProductMapper.self)
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .formSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.systemBackground
        setupUI()
        localizeTitle()
        bindViewModel()
        loadInitialData()
        configureAccessibility()
    }

    // MARK: - UI Setup

    private func localizeTitle() {
        self.title = NSLocalizedString("Add Product", comment: "Title for Add Product form")
    }

    private func setupUI() {
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        scrollView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])

        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stackView)
        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -16)
        ])

        func field(label: UILabel, control: UIView) -> UIStackView {
            let s = UIStackView(arrangedSubviews: [label, control])
            s.axis = .vertical
            s.spacing = 6
            return s
        }

        // Name
        nameLabel.text = NSLocalizedString("Name", comment: "")
        nameTextField.borderStyle = .roundedRect
        nameTextField.placeholder = NSLocalizedString("Product name", comment: "")
        nameTextField.delegate = self
        nameTextField.addTarget(self, action: #selector(nameChanged(_:)), for: .editingChanged)

        // Code
        codeLabel.text = NSLocalizedString("Code", comment: "")
        codeTextField.borderStyle = .roundedRect
        codeTextField.placeholder = NSLocalizedString("SKU or code", comment: "")
        codeTextField.delegate = self
        codeTextField.addTarget(self, action: #selector(codeChanged(_:)), for: .editingChanged)

        // Description
        descriptionLabel.text = NSLocalizedString("Description", comment: "")
        descriptionTextView.layer.borderColor = UIColor.systemGray4.cgColor
        descriptionTextView.layer.borderWidth = 1.0
        descriptionTextView.layer.cornerRadius = 6
        descriptionTextView.delegate = self

        // Master Category
        masterCategoryLabel.text = NSLocalizedString("Master Category", comment: "")
        masterCategoryPicker.dataSource = self
        masterCategoryPicker.delegate = self
        masterCategoryPicker.tag = 1

        // Sub Category
        subCategoryLabel.text = NSLocalizedString("Subcategory", comment: "")
        subCategoryPicker.dataSource = self
        subCategoryPicker.delegate = self
        subCategoryPicker.tag = 2

        // Vendor
        vendorLabel.text = NSLocalizedString("Vendor", comment: "")
        vendorPicker.dataSource = self
        vendorPicker.delegate = self
        vendorPicker.tag = 3

        // Cost
        costLabel.text = NSLocalizedString("Cost", comment: "")
        costTextField.borderStyle = .roundedRect
        costTextField.keyboardType = .decimalPad
        costTextField.text = "0.00"
        costTextField.delegate = self
        costTextField.addTarget(self, action: #selector(costChanged(_:)), for: .editingChanged)

        // Price
        priceLabel.text = NSLocalizedString("Price", comment: "")
        priceTextField.borderStyle = .roundedRect
        priceTextField.keyboardType = .decimalPad
        priceTextField.text = "0.00"
        priceTextField.delegate = self
        priceTextField.addTarget(self, action: #selector(priceChanged(_:)), for: .editingChanged)

        // Validation
        validationLabel.textColor = UIColor.systemRed
        validationLabel.numberOfLines = 0
        validationLabel.font = UIFont.preferredFont(forTextStyle: .footnote)

        // Buttons
        buttonStackView.axis = .horizontal
        buttonStackView.spacing = 12
        buttonStackView.distribution = .fillEqually

        saveButton.setTitle(NSLocalizedString("Save", comment: ""), for: .normal)
        saveButton.addTarget(self, action: #selector(savePressed), for: .touchUpInside)

        resetButton.setTitle(NSLocalizedString("Reset", comment: ""), for: .normal)
        resetButton.addTarget(self, action: #selector(resetPressed), for: .touchUpInside)

        cancelButton.setTitle(NSLocalizedString("Cancel", comment: ""), for: .normal)
        cancelButton.addTarget(self, action: #selector(cancelPressed), for: .touchUpInside)

        buttonStackView.addArrangedSubview(saveButton)
        buttonStackView.addArrangedSubview(resetButton)
        buttonStackView.addArrangedSubview(cancelButton)

        // Assemble
        stackView.addArrangedSubview(field(label: nameLabel, control: nameTextField))
        stackView.addArrangedSubview(field(label: codeLabel, control: codeTextField))
        stackView.addArrangedSubview(field(label: descriptionLabel, control: descriptionTextView))
        stackView.addArrangedSubview(field(label: masterCategoryLabel, control: masterCategoryPicker))
        stackView.addArrangedSubview(field(label: subCategoryLabel, control: subCategoryPicker))
        stackView.addArrangedSubview(field(label: vendorLabel, control: vendorPicker))
        stackView.addArrangedSubview(field(label: costLabel, control: costTextField))
        stackView.addArrangedSubview(field(label: priceLabel, control: priceTextField))
        stackView.addArrangedSubview(validationLabel)
        stackView.addArrangedSubview(buttonStackView)
    }

    private func field(label: UILabel, control: UIView) -> UIStackView {
        let s = UIStackView(arrangedSubviews: [label, control])
        s.axis = .vertical
        s.spacing = 6
        return s
    }

    private func configureAccessibility() {
        nameTextField.accessibilityLabel = NSLocalizedString("Product name", comment: "")
        codeTextField.accessibilityLabel = NSLocalizedString("Product code", comment: "")
        descriptionTextView.isAccessibilityElement = true
        masterCategoryPicker.accessibilityLabel = NSLocalizedString("Master category", comment: "")
        subCategoryPicker.accessibilityLabel = NSLocalizedString("Subcategory", comment: "")
        vendorPicker.accessibilityLabel = NSLocalizedString("Vendor", comment: "")
        costTextField.accessibilityLabel = NSLocalizedString("Cost", comment: "")
        priceTextField.accessibilityLabel = NSLocalizedString("Price", comment: "")
        saveButton.accessibilityLabel = NSLocalizedString("Save", comment: "")
        resetButton.accessibilityLabel = NSLocalizedString("Reset", comment: "")
        cancelButton.accessibilityLabel = NSLocalizedString("Cancel", comment: "")
    }

    // MARK: - Data Loading

    private func loadInitialData() {
        let masterRepo = container.resolve(MasterCategoryRepository.self)
        masterRepo.getAllMasterCategories { [weak self] categories in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let placeholder = MasterCategory(id: "", name: NSLocalizedString("Select Master", comment: ""))
                self.masterCategories = [placeholder] + categories
                self.masterCategoryPicker.reloadAllComponents()
                self.selectedMasterIndex = nil

                // Apply initial master selection if provided by VM
                if let initialMaster = self.viewModel.initialMasterIndex {
                    let idx = min(initialMaster + 1, self.masterCategories.count - 1)
                    self.masterCategoryPicker.selectRow(idx, inComponent: 0, animated: false)
                    self.selectedMasterIndex = idx
                }
            }
        }

        let vendorRepo = container.resolve(VendorRepository.self)
        vendorRepo.getAllVendors { [weak self] vend in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let placeholder = Vendor(id: "", name: NSLocalizedString("Select Vendor", comment: ""))
                self.vendors = [placeholder] + vend
                self.vendorPicker.reloadAllComponents()
                self.selectedVendorIndex = nil

                if let initialVendor = self.viewModel.initialVendorIndex {
                    let idx = min(initialVendor + 1, self.vendors.count - 1)
                    self.vendorPicker.selectRow(idx, inComponent: 0, animated: false)
                    self.selectedVendorIndex = idx
                }
            }
        }
        // Subcategories will be loaded after master is selected
    }

    private func loadThirdCategories(forMasterId masterId: String) {
        let thirdRepo = container.resolve(ThirdCategoryRepository.self)
        thirdRepo.getThirdCategories(forMasterId: masterId) { [weak self] categories in
            DispatchQueue.main.async {
                guard let self = self else { return }
                let placeholder = ThirdCategory(id: "", name: NSLocalizedString("Select Subcategory", comment: ""))
                self.subCategories = [placeholder] + categories
                self.subCategoryPicker.reloadAllComponents()
                self.selectedSubIndex = nil
            }
        }
    }

    // MARK: - Bindings

    private func bindViewModel() {
        viewModel.masterCategoriesPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] cats in
                guard let self = self else { return }
                let placeholder = MasterCategory(id: "", name: NSLocalizedString("Select Master", comment: ""))
                self.masterCategories = [placeholder] + cats
                self.masterCategoryPicker.reloadAllComponents()
            }
            .store(in: &cancellables)

        viewModel.vendorsPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] vend in
                guard let self = self else { return }
                let placeholder = Vendor(id: "", name: NSLocalizedString("Select Vendor", comment: ""))
                self.vendors = [placeholder] + vend
                self.vendorPicker.reloadAllComponents()
            }
            .store(in: &cancellables)

        viewModel.validationPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] message in
                self?.validationLabel.text = message ?? ""
            }
            .store(in: &cancellables)

        viewModel.saveResultPublisher
            .receive(on: RunLoop.main)
            .sink { [weak self] success in
                if success {
                    self?.presentSaveSuccessAndDismiss()
                } else {
                    self?.validationLabel.text = NSLocalizedString("Failed to save product. Please check inputs.", comment: "")
                }
            }
            .store(in: &cancellables)

        // Initialize UI values from VM if available
        if let currentName = viewModel.initialName {
            nameTextField.text = currentName
        }
        if let currentCode = viewModel.initialCode {
            codeTextField.text = currentCode
        }
        if let currentDesc = viewModel.initialDescription {
            descriptionTextView.text = currentDesc
        }
        if let c = viewModel.initialCost {
            costTextField.text = String(format: "%.2f", c)
        }
        if let p = viewModel.initialPrice {
            priceTextField.text = String(format: "%.2f", p)
        }

        // Selections will be applied after data loads via initialMasterIndex
    }

    // MARK: - Actions

    @objc private func savePressed() {
        if let product = productFromUI() {
            viewModel.save(product: product)
        } else {
            viewModel.save()
        }
    }

    @objc private func resetPressed() {
        viewModel.reset()
        nameTextField.text = ""
        codeTextField.text = ""
        descriptionTextView.text = ""
        costTextField.text = "0.00"
        priceTextField.text = "0.00"
        masterCategoryPicker.selectRow(0, inComponent: 0, animated: false)
        subCategoryPicker.selectRow(0, inComponent: 0, animated: false)
        vendorPicker.selectRow(0, inComponent: 0, animated: false)
        selectedMasterIndex = nil
        selectedSubIndex = nil
        selectedVendorIndex = nil
        validationLabel.text = ""
    }

    @objc private func cancelPressed() {
        dismiss(animated: true, completion: nil)
    }

    // MARK: - Helpers

    private func productFromUI() -> DomainProduct? {
        guard let name = nameTextField.text, !name.isEmpty else { return nil }
        let code = codeTextField.text ?? ""
        let description = descriptionTextView.text ?? ""

        let masterId = (selectedMasterIndex.flatMap { idx in
            idx > 0 ? masterCategories[idx].id : nil
        })
        let subId = (selectedSubIndex.flatMap { idx in
            idx > 0 ? subCategories[idx].id : nil
        })
        let vendorId = (selectedVendorIndex.flatMap { idx in
            idx > 0 ? vendors[idx].id : nil
        })

        let cost = Double(costTextField.text ?? "") ?? 0.0
        let price = Double(priceTextField.text ?? "") ?? 0.0

        let uiState = UIProductState(
            name: name,
            code: code,
            description: description,
            masterCategoryId: masterId,
            subCategoryId: subId,
            vendorId: vendorId,
            cost: cost,
            price: price
        )

        return productMapper.mapToDomainProduct(from: uiState)
    }

    private func presentSaveSuccessAndDismiss() {
        let title = NSLocalizedString("Success", comment: "")
        let message = NSLocalizedString("Product saved successfully.", comment: "")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default) { [weak self] _ in
            self?.dismiss(animated: true, completion: nil)
            NotificationCenter.default.post(name: .didAddProduct, object: nil)
        })
        present(alert, animated: true, completion: nil)
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == nameTextField {
            codeTextField.becomeFirstResponder()
        } else if textField == codeTextField {
            descriptionTextView.becomeFirstResponder()
        } else if textField == costTextField || textField == priceTextField {
            textField.resignFirstResponder()
            savePressed()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }

    // MARK: - UITextViewDelegate

    func textViewDidChange(_ textView: UITextView) {
        viewModel.setDescription(textView.text)
    }

    // MARK: - UIPickerViewDataSource & Delegate

    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        switch pickerView.tag {
        case 1:
            return masterCategories.count
        case 2:
            return subCategories.count
        case 3:
            return vendors.count
        default:
            return 0
        }
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        switch pickerView.tag {
        case 1:
            return masterCategories[row].name
        case 2:
            return subCategories[row].name
        case 3:
            return vendors[row].name
        default:
            return nil
        }
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch pickerView.tag {
        case 1:
            selectedMasterIndex = row
        case 2:
            selectedSubIndex = row
        case 3:
            selectedVendorIndex = row
        default:
            break
        }
    }

    // MARK: - Notifications

}

// MARK: - Notification Extension
extension Notification.Name {
    static let didAddProduct = Notification.Name("didAddProductNotification")
}

// MARK: - Protocols & DI Adaptors

protocol MasterCategoryRepository {
    func getAllMasterCategories(_ completion: @escaping ([FormAddProductViewController.MasterCategory]) -> Void)
}

protocol VendorRepository {
    func getAllVendors(_ completion: @escaping ([FormAddProductViewController.Vendor]) -> Void)
}

protocol ThirdCategoryRepository {
    func getThirdCategories(forMasterId masterId: String, _ completion: @escaping ([FormAddProductViewController.ThirdCategory]) -> Void)
}

protocol DependencyContainer {
    func resolve<Service>(_ type: Service.Type) -> Service
}

protocol FormAddProductViewModel {
    var masterCategoriesPublisher: AnyPublisher<[FormAddProductViewController.MasterCategory], Never> { get }
    var vendorsPublisher: AnyPublisher<[FormAddProductViewController.Vendor], Never> { get }
    var validationPublisher: AnyPublisher<String?, Never> { get }
    var saveResultPublisher: AnyPublisher<Bool, Never> { get }

    var initialName: String? { get }
    var initialCode: String? { get }
    var initialDescription: String? { get }
    var initialMasterIndex: Int? { get }
    var initialVendorIndex: Int? { get }
    var initialCost: Double? { get }
    var initialPrice: Double? { get }

    func setSelectedMasterCategoryId(_ id: String)
    func setSelectedSubCategoryId(_ id: String?)
    func setSelectedVendorId(_ id: String?)
    func setDescription(_ text: String)

    func save(product: FormAddProductViewController.DomainProduct)
    func save()
    func reset()
}

protocol ProductMapper {
    func mapToDomainProduct(from uiState: FormAddProductViewController.UIProductState) -> FormAddProductViewController.DomainProduct
}