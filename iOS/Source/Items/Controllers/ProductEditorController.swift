import UIKit

// MARK: - Models

struct Product: Equatable {
    var id: String?
    var code: String
    var name: String
    var category: String?
    var supplier: String?
    var barcode: String?
    var price: Double
    var cost: Double
    var stock: Int
    var reorderLevel: Int
    var taxRate: Double // percent, e.g. 7.5 means 7.5%
    var description: String?
    
    static func empty() -> Product {
        return Product(id: nil,
                       code: "",
                       name: "",
                       category: nil,
                       supplier: nil,
                       barcode: nil,
                       price: 0.0,
                       cost: 0.0,
                       stock: 0,
                       reorderLevel: 0,
                       taxRate: 0.0,
                       description: "")
    }
}

// MARK: - Data Fetcher (In-Memory Mock)

protocol ProductFetching {
    func createProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
    func updateProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void)
    func deleteProduct(_ id: String, completion: @escaping (Result<Void, Error>) -> Void)
}

enum ProductStoreError: Error {
    case notFound
    case invalidInput
}

final class InMemoryProductFetcher: ProductFetching {
    static let shared = InMemoryProductFetcher()
    private var storage: [String: Product] = [:]
    
    private init() {}
    
    func createProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        var p = product
        let newId = UUID().uuidString
        p.id = newId
        storage[newId] = p
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            completion(.success(p))
        }
    }
    
    func updateProduct(_ product: Product, completion: @escaping (Result<Product, Error>) -> Void) {
        guard let id = product.id, storage[id] != nil else {
            DispatchQueue.main.async {
                completion(.failure(ProductStoreError.notFound))
            }
            return
        }
        storage[id] = product
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            completion(.success(product))
        }
    }
    
    func deleteProduct(_ id: String, completion: @escaping (Result<Void, Error>) -> Void) {
        if storage[id] != nil {
            storage.removeValue(forKey: id)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                completion(.success(()))
            }
        } else {
            DispatchQueue.main.async {
                completion(.failure(ProductStoreError.notFound))
            }
        }
    }
}

// MARK: - Notifications

extension Notification.Name {
    static let productListShouldRefresh = Notification.Name("productListShouldRefresh")
    static let productSelected = Notification.Name("productSelected")
}

// MARK: - Editor Controller

final class ProductEditorController: UIViewController {
    
    // MARK: - UI Elements
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let brandingImageView = UIImageView()
    
    // Fields
    private let codeField = UITextField()
    private let codeIndicator = UILabel()
    private let codeErrorLabel = UILabel()
    
    private let nameField = UITextField()
    private let nameIndicator = UILabel()
    private let nameErrorLabel = UILabel()
    
    private let categoryField = UITextField()
    private let categoryIndicator = UILabel()
    
    private let supplierField = UITextField()
    private let supplierIndicator = UILabel()
    
    private let barcodeField = UITextField()
    private let barcodeIndicator = UILabel()
    
    private let priceField = UITextField()
    private let priceIndicator = UILabel()
    private let priceErrorLabel = UILabel()
    
    private let costField = UITextField()
    private let costIndicator = UILabel()
    private let costErrorLabel = UILabel()
    
    private let stockField = UITextField()
    private let stockIndicator = UILabel()
    private let stockErrorLabel = UILabel()
    
    private let reorderField = UITextField()
    private let reorderIndicator = UILabel()
    private let reorderErrorLabel = UILabel()
    
    private let taxField = UITextField()
    private let taxIndicator = UILabel()
    private let taxErrorLabel = UILabel()
    
    private let descriptionView = UITextView()
    
    // Buttons
    private let saveButton = UIButton(type: .system)
    private let addNewButton = UIButton(type: .system)
    private let clearButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)
    
    // Category Picker
    private let categoryPicker = UIPickerView()
    private let categories = ["Electronics", "Clothing", "Home", "Grocery", "Sports"]
    
    // State
    private enum EditState {
        case addNew
        case editing(Product)
    }
    private var state: EditState = .addNew
    private var currentProduct: Product = Product.empty() {
        didSet {
            // Keep in sync if needed
        }
    }
    
    // Formatter helpers
    private let currencyFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.locale = Locale.current
        return f
    }()
    private let decimalFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.locale = Locale.current
        return f
    }()
    
    // Tax formatter helper (percent style will be handled manually for clarity)
    // Data fetcher
    private let fetcher: ProductFetching = InMemoryProductFetcher.shared
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        setupActions()
        setupObservers()
        setState(.addNew)
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        // Branding image in top-right
        brandingImageView.image = UIImage(named: "BrandingLogo")
        brandingImageView.contentMode = .scaleAspectFit
        brandingImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(brandingImageView)
        NSLayoutConstraint.activate([
            brandingImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            brandingImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            brandingImageView.widthAnchor.constraint(equalToConstant: 120),
            brandingImageView.heightAnchor.constraint(equalToConstant: 40)
        ])
        
        // Scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        // Stack
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -16)
        ])
        
        // Helper to create field rows
        func fieldRow(label: String, field: UIView, errorLabel: UILabel?, required: Bool) -> UIStackView {
            let labelView = UILabel()
            labelView.text = NSLocalizedString(label, comment: "")
            labelView.font = UIFont.systemFont(ofSize: 14, weight: .regular)
            labelView.textColor = .label
            labelView.setContentHuggingPriority(.defaultHigh, for: .vertical)
            
            let indicator = UILabel()
            indicator.text = required ? "*" : ""
            indicator.textColor = .systemRed
            indicator.font = UIFont.systemFont(ofSize: 14, weight: .bold)
            indicator.isAccessibilityElement = false
            
            if let tf = field as? UITextField {
                tf.borderStyle = .roundedRect
                tf.translatesAutoresizingMaskIntoConstraints = false
                tf.heightAnchor.constraint(equalToConstant: 40).isActive = true
                tf.textAlignment = .left
                tf.accessibilityLabel = labelView.text
            }
            let hStack = UIStackView(arrangedSubviews: [field, indicator])
            hStack.axis = .horizontal
            hStack.spacing = 8
            hStack.alignment = .center
            field.accessibilityTraits = .keyboardKey
            let vStack = UIStackView(arrangedSubviews: [labelView, hStack])
            vStack.axis = .vertical
            vStack.spacing = 4
            if let ev = errorLabel {
                ev.textColor = .systemRed
                ev.font = UIFont.systemFont(ofSize: 12)
                ev.numberOfLines = 0
                vStack.addArrangedSubview(ev)
            }
            return vStack
        }
        
        // Code
        codeField.borderStyle = .roundedRect
        codeField.placeholder = NSLocalizedString("Enter product code", comment: "")
        codeField.autocapitalizationType = .allCharacters
        codeIndicator.text = "*"
        codeIndicator.textColor = .red
        codeErrorLabel.text = ""
        codeErrorLabel.numberOfLines = 0
        codeErrorLabel.font = UIFont.systemFont(ofSize: 12)
        let codeRow = fieldRow(label: "ProductCode", field: codeField, errorLabel: codeErrorLabel, required: true)
        // Name
        nameField.borderStyle = .roundedRect
        nameField.placeholder = NSLocalizedString("Enter product name", comment: "")
        nameIndicator.text = "*"
        nameIndicator.textColor = .red
        nameErrorLabel.text = ""
        nameErrorLabel.numberOfLines = 0
        nameErrorLabel.font = UIFont.systemFont(ofSize: 12)
        let nameRow = fieldRow(label: "ProductName", field: nameField, errorLabel: nameErrorLabel, required: true)
        // Category
        categoryField.borderStyle = .roundedRect
        categoryField.placeholder = NSLocalizedString("Select category", comment: "")
        categoryIndicator.text = ""
        let categoryRow = fieldRow(label: "Category", field: categoryField, errorLabel: nil, required: false)
        // Setup picker
        categoryPicker.dataSource = self
        categoryPicker.delegate = self
        categoryField.inputView = categoryPicker
        
        // Supplier
        supplierField.borderStyle = .roundedRect
        supplierField.placeholder = NSLocalizedString("Supplier (optional)", comment: "")
        let supplierRow = fieldRow(label: "Supplier", field: supplierField, errorLabel: nil, required: false)
        
        // Barcode
        barcodeField.borderStyle = .roundedRect
        barcodeField.placeholder = NSLocalizedString("Barcode (optional)", comment: "")
        let barcodeRow = fieldRow(label: "Barcode", field: barcodeField, errorLabel: nil, required: false)
        
        // Price
        priceField.borderStyle = .roundedRect
        priceField.placeholder = NSLocalizedString("Price", comment: "")
        priceField.keyboardType = .decimalPad
        priceField.textAlignment = .right
        priceErrorLabel.text = ""
        priceErrorLabel.numberOfLines = 0
        let priceRow = fieldRow(label: "Price", field: priceField, errorLabel: priceErrorLabel, required: false)
        
        // Cost
        costField.borderStyle = .roundedRect
        costField.placeholder = NSLocalizedString("Cost", comment: "")
        costField.keyboardType = .decimalPad
        costField.textAlignment = .right
        costErrorLabel.text = ""
        costErrorLabel.numberOfLines = 0
        let costRow = fieldRow(label: "Cost", field: costField, errorLabel: costErrorLabel, required: false)
        
        // Stock
        stockField.borderStyle = .roundedRect
        stockField.placeholder = NSLocalizedString("Stock", comment: "")
        stockField.keyboardType = .numberPad
        stockField.textAlignment = .right
        stockErrorLabel.text = ""
        stockErrorLabel.numberOfLines = 0
        let stockRow = fieldRow(label: "Stock", field: stockField, errorLabel: stockErrorLabel, required: false)
        
        // Reorder Level
        reorderField.borderStyle = .roundedRect
        reorderField.placeholder = NSLocalizedString("Reorder Level", comment: "")
        reorderField.keyboardType = .numberPad
        reorderField.textAlignment = .right
        reorderErrorLabel.text = ""
        reorderErrorLabel.numberOfLines = 0
        let reorderRow = fieldRow(label: "ReorderLevel", field: reorderField, errorLabel: reorderErrorLabel, required: false)
        
        // Tax
        taxField.borderStyle = .roundedRect
        taxField.placeholder = NSLocalizedString("Tax Rate (%)", comment: "")
        taxField.keyboardType = .decimalPad
        taxField.textAlignment = .right
        taxErrorLabel.text = ""
        taxErrorLabel.numberOfLines = 0
        let taxRow = fieldRow(label: "TaxRate", field: taxField, errorLabel: taxErrorLabel, required: false)
        
        // Description
        let descriptionLabel = UILabel()
        descriptionLabel.text = NSLocalizedString("Description", comment: "")
        descriptionLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        descriptionView.layer.borderColor = UIColor.systemGray4.cgColor
        descriptionView.layer.borderWidth = 1.0
        descriptionView.layer.cornerRadius = 6
        descriptionView.translatesAutoresizingMaskIntoConstraints = false
        descriptionView.heightAnchor.constraint(equalToConstant: 120).isActive = true
        descriptionView.font = UIFont.systemFont(ofSize: 14)
        descriptionView.accessibilityLabel = NSLocalizedString("Description", comment: "")
        let descriptionStack = UIStackView(arrangedSubviews: [descriptionLabel, descriptionView])
        descriptionStack.axis = .vertical
        descriptionStack.spacing = 6
        
        // Buttons
        saveButton.setTitle(NSLocalizedString("Save", comment: ""), for: .normal)
        addNewButton.setTitle(NSLocalizedString("Add New", comment: ""), for: .normal)
        clearButton.setTitle(NSLocalizedString("Clear", comment: ""), for: .normal)
        deleteButton.setTitle(NSLocalizedString("Delete", comment: ""), for: .normal)
        deleteButton.isEnabled = false
        
        let buttonStack = UIStackView(arrangedSubviews: [saveButton, addNewButton, clearButton, deleteButton])
        buttonStack.axis = .horizontal
        buttonStack.spacing = 8
        buttonStack.distribution = .fillEqually
        
        // Add to stack
        stack.addArrangedSubview(codeRow)
        stack.addArrangedSubview(nameRow)
        stack.addArrangedSubview(categoryRow)
        stack.addArrangedSubview(supplierRow)
        stack.addArrangedSubview(barcodeRow)
        stack.addArrangedSubview(priceRow)
        stack.addArrangedSubview(costRow)
        stack.addArrangedSubview(stockRow)
        stack.addArrangedSubview(reorderRow)
        stack.addArrangedSubview(taxRow)
        stack.addArrangedSubview(descriptionStack)
        stack.addArrangedSubview(buttonStack)
        
        // Accessibility
        [codeField, nameField, categoryField, supplierField, barcodeField, priceField, costField, stockField, reorderField, taxField].forEach {
            $0.accessibilityTraits = .keyboardKey
        }
    }
    
    private func setupActions() {
        codeField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        nameField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        categoryField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        supplierField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        barcodeField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        priceField.addTarget(self, action: #selector(priceFieldDidChange(_:)), for: .editingChanged)
        costField.addTarget(self, action: #selector(costFieldDidChange(_:)), for: .editingChanged)
        stockField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        reorderField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        taxField.addTarget(self, action: #selector(taxFieldDidChange(_:)), for: .editingChanged)
        descriptionView.delegate = self
        
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        addNewButton.addTarget(self, action: #selector(addNewTapped), for: .touchUpInside)
        clearButton.addTarget(self, action: #selector(clearTapped), for: .touchUpInside)
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        
        // Dismiss keyboard on tapping outside
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    private func setupObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleProductSelected(_:)), name: .productSelected, object: nil)
    }
    
    // MARK: - State
    
    private func setState(_ newState: EditState) {
        state = newState
        switch newState {
        case .addNew:
            currentProduct = Product.empty()
            updateUIFromProduct()
            navigationItem.title = NSLocalizedString("Add Product", comment: "")
            deleteButton.isEnabled = false
        case .editing(let p):
            currentProduct = p
            updateUIFromProduct()
            navigationItem.title = NSLocalizedString("Edit Product", comment: "")
            deleteButton.isEnabled = true
        }
        clearValidationStates()
    }
    
    // MARK: - UI Binding
    
    private func updateUIFromProduct() {
        codeField.text = currentProduct.code
        nameField.text = currentProduct.name
        categoryField.text = currentProduct.category
        supplierField.text = currentProduct.supplier
        barcodeField.text = currentProduct.barcode
        
        switch state {
        case .addNew:
            // Do not prefill currency fields for new; keep empty
            priceField.text = ""
            costField.text = ""
            priceField.placeholder = currencyFormatter.string(from: NSNumber(value: 0.0))
            costField.placeholder = currencyFormatter.string(from: NSNumber(value: 0.0))
        case .editing:
            if currentProduct.price.isFinite {
                priceField.text = currencyFormatter.string(from: NSNumber(value: currentProduct.price))
            } else {
                priceField.text = ""
            }
            if currentProduct.cost.isFinite {
                costField.text = currencyFormatter.string(from: NSNumber(value: currentProduct.cost))
            } else {
                costField.text = ""
            }
        }
        
        priceField.textAlignment = .right
        costField.textAlignment = .right
        
        stockField.text = currentProduct.stock > 0 ? "\(currentProduct.stock)" : ""
        reorderField.text = currentProduct.reorderLevel > 0 ? "\(currentProduct.reorderLevel)" : ""
        taxField.text = currentProduct.taxRate > 0 ? "\(currentProduct.taxRate)%" : ""
        descriptionView.text = currentProduct.description ?? ""
    }
    
    private func applyBorderIfInvalid(_ tf: UITextField, invalid: Bool) {
        if invalid {
            tf.layer.borderColor = UIColor.systemRed.cgColor
            tf.layer.borderWidth = 1.0
        } else {
            tf.layer.borderColor = UIColor.clear.cgColor
            tf.layer.borderWidth = 0.0
        }
    }
    
    private func clearValidationStates() {
        let errorLabels: [UILabel] = [codeErrorLabel, nameErrorLabel, priceErrorLabel, costErrorLabel, stockErrorLabel, reorderErrorLabel, taxErrorLabel]
        for l in errorLabels { l.text = "" }
        // Clear borders
        let fields: [UITextField] = [codeField, nameField, priceField, costField, stockField, reorderField, taxField]
        for f in fields { f.layer.borderColor = UIColor.clear.cgColor; f.layer.borderWidth = 0.0 }
    }
    
    // MARK: - Actions
    
    @objc private func saveTapped() {
        // Update product from fields
        if !validateInputs() {
            return
        }
        // Persist
        let productToSave = currentProduct
        switch state {
        case .addNew:
            fetcher.createProduct(productToSave) { [weak self] result in
                self?.handlePersistenceResult(result)
            }
        case .editing(let existing):
            var updated = productToSave
            updated.id = existing.id
            fetcher.updateProduct(updated) { [weak self] result in
                self?.handlePersistenceResult(result)
            }
        }
    }
    
    @objc private func addNewTapped() {
        setState(.addNew)
    }
    
    @objc private func clearTapped() {
        currentProduct = Product.empty()
        updateUIFromProduct()
        clearValidationStates()
    }
    
    @objc private func deleteTapped() {
        guard case .editing(let p) = state, let id = p.id else { return }
        let alert = UIAlertController(title: NSLocalizedString("Confirm Delete", comment: ""), message: NSLocalizedString("Are you sure you want to delete this product?", comment: ""), preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("Cancel", comment: ""), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: NSLocalizedString("Delete", comment: ""), style: .destructive, handler: { [weak self] _ in
            self?.deleteProduct(withId: id)
        }))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Validation
    
    private func validateInputs() -> Bool {
        var isValid = true
        // Code
        let codeOK = !(currentProduct.code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if !codeOK {
            codeErrorLabel.text = NSLocalizedString("Code is required", comment: "")
            applyBorderIfInvalid(codeField, invalid: true)
            isValid = false
        } else {
            codeErrorLabel.text = ""
            applyBorderIfInvalid(codeField, invalid: false)
        }
        // Name
        let nameOK = !(currentProduct.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        if !nameOK {
            nameErrorLabel.text = NSLocalizedString("Name is required", comment: "")
            applyBorderIfInvalid(nameField, invalid: true)
            isValid = false
        } else {
            nameErrorLabel.text = ""
            applyBorderIfInvalid(nameField, invalid: false)
        }
        // Price
        if let priceVal = parseDoubleFromCurrency(text: priceField.text) {
            if priceVal < 0 {
                priceErrorLabel.text = NSLocalizedString("Price cannot be negative", comment: "")
                isValid = false
                applyBorderIfInvalid(priceField, invalid: true)
            } else {
                priceErrorLabel.text = ""
                currentProduct.price = priceVal
                applyBorderIfInvalid(priceField, invalid: false)
            }
        } else {
            priceErrorLabel.text = NSLocalizedString("Invalid price", comment: "")
            isValid = false
            applyBorderIfInvalid(priceField, invalid: true)
        }
        // Cost
        if let costVal = parseDoubleFromCurrency(text: costField.text) {
            if costVal < 0 {
                costErrorLabel.text = NSLocalizedString("Cost cannot be negative", comment: "")
                isValid = false
                applyBorderIfInvalid(costField, invalid: true)
            } else {
                costErrorLabel.text = ""
                currentProduct.cost = costVal
                applyBorderIfInvalid(costField, invalid: false)
            }
        } else {
            costErrorLabel.text = NSLocalizedString("Invalid cost", comment: "")
            isValid = false
            applyBorderIfInvalid(costField, invalid: true)
        }
        // Stock
        if let stockVal = parseIntFrom(text: stockField.text) {
            if stockVal < 0 { stockErrorLabel.text = NSLocalizedString("Stock must be non-negative", comment: "") ; isValid = false; stockField.layer.borderColor = UIColor.systemRed.cgColor; stockField.layer.borderWidth = 1.0 }
            else { stockErrorLabel.text = ""; currentProduct.stock = stockVal; stockField.layer.borderColor = UIColor.clear.cgColor; stockField.layer.borderWidth = 0.0 }
        } else {
            stockErrorLabel.text = NSLocalizedString("Invalid stock", comment: "")
            isValid = false
            stockField.layer.borderColor = UIColor.systemRed.cgColor
            stockField.layer.borderWidth = 1.0
        }
        // Reorder
        if let reorderVal = parseIntFrom(text: reorderField.text) {
            if reorderVal < 0 { reorderErrorLabel.text = NSLocalizedString("Reorder level must be non-negative", comment: "") ; isValid = false; reorderField.layer.borderColor = UIColor.systemRed.cgColor; reorderField.layer.borderWidth = 1.0 }
            else { reorderErrorLabel.text = ""; currentProduct.reorderLevel = reorderVal; reorderField.layer.borderColor = UIColor.clear.cgColor; reorderField.layer.borderWidth = 0.0 }
        } else {
            reorderErrorLabel.text = NSLocalizedString("Invalid reorder level", comment: "")
            isValid = false
            reorderField.layer.borderColor = UIColor.systemRed.cgColor
            reorderField.layer.borderWidth = 1.0
        }
        // Tax
        if let taxVal = parseDoubleFromPercent(text: taxField.text) {
            if taxVal < 0 { taxErrorLabel.text = NSLocalizedString("Tax rate must be non-negative", comment: "") ; isValid = false; taxField.layer.borderColor = UIColor.systemRed.cgColor; taxField.layer.borderWidth = 1.0 }
            else { taxErrorLabel.text = ""; currentProduct.taxRate = taxVal; taxField.layer.borderColor = UIColor.clear.cgColor; taxField.layer.borderWidth = 0.0 }
        } else {
            taxErrorLabel.text = NSLocalizedString("Invalid tax rate", comment: "")
            isValid = false
            taxField.layer.borderColor = UIColor.systemRed.cgColor
            taxField.layer.borderWidth = 1.0
        }
        // Other fields
        currentProduct.code = codeField.text ?? ""
        currentProduct.name = nameField.text ?? ""
        currentProduct.category = categoryField.text
        currentProduct.supplier = supplierField.text
        currentProduct.barcode = barcodeField.text
        currentProduct.description = descriptionView.text
        
        // If in AddNew, ensure price/cost may be empty when the user hasn't entered anything
        if case .addNew = state {
            if priceField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
                currentProduct.price = 0.0
            }
            if costField.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == true {
                currentProduct.cost = 0.0
            }
        }
        
        return isValid
    }
    
    // MARK: - Persistence Handlers
    
    private func handlePersistenceResult(_ result: Result<Product, Error>) {
        switch result {
        case .success(let product):
            // Notify list to refresh
            NotificationCenter.default.post(name: .productListShouldRefresh, object: nil)
            // If added, switch to editing mode
            if case .addNew = state {
                setState(.editing(product))
            } else if case .editing = state {
                currentProduct = product
                updateUIFromProduct()
            }
        case .failure:
            showErrorToast(NSLocalizedString("Operation failed. Please try again.", comment: ""))
        }
    }
    
    private func deleteProduct(withId id: String) {
        fetcher.deleteProduct(id) { [weak self] result in
            switch result {
            case .success:
                NotificationCenter.default.post(name: .productListShouldRefresh, object: nil)
                self?.setState(.addNew)
                self?.showInfoToast(NSLocalizedString("Product deleted", comment: ""))
            case .failure:
                self?.showErrorToast(NSLocalizedString("Could not delete product", comment: ""))
            }
        }
    }
    
    // MARK: - Helpers
    
    private func parseDoubleFromCurrency(text: String?) -> Double? {
        guard let t = text?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        let cleaned = t.replacingOccurrences(of: currencySymbol(), with: "")
        if let v = decimalFormatter.number(from: cleaned) {
            return v.doubleValue
        } else if let v = Double(cleaned) {
            return v
        }
        return nil
    }
    
    private func parseDoubleFrom(text: String?) -> Double? {
        guard let t = text?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        if let v = decimalFormatter.number(from: t) {
            return v.doubleValue
        } else if let v = Double(t) {
            return v
        }
        return nil
    }
    
    private func parseIntFrom(text: String?) -> Int? {
        guard let t = text?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        if let v = Int(t) { return v }
        return nil
    }
    
    private func parseDoubleFromPercent(text: String?) -> Double? {
        // Expect input like "7.5%" or "7.5"
        guard let t = text?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        let stripped = t.replacingOccurrences(of: "%", with: "")
        if let v = decimalFormatter.number(from: stripped) {
            return v.doubleValue
        } else if let v = Double(stripped) {
            return v
        }
        return nil
    }
    
    private func currencySymbol() -> String {
        return Locale.current.currencySymbol ?? "$"
    }
    
    private func showInfoToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                alert.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    private func showErrorToast(_ message: String) {
        let alert = UIAlertController(title: NSLocalizedString("Error", comment: ""), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: ""), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - Notifications
    
    @objc private func handleProductSelected(_ notification: Notification) {
        if let product = notification.object as? Product {
            setState(.editing(product))
        }
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    // MARK: - Field Changes
    
    @objc private func textFieldDidChange(_ textField: UITextField) {
        // Basic two-way binding
        if textField === codeField {
            currentProduct.code = textField.text ?? ""
        } else if textField === nameField {
            currentProduct.name = textField.text ?? ""
        } else if textField === categoryField {
            currentProduct.category = textField.text
        } else if textField === supplierField {
            currentProduct.supplier = textField.text
        } else if textField === barcodeField {
            currentProduct.barcode = textField.text
        } else if textField === stockField {
            currentProduct.stock = parseIntFrom(text: textField.text) ?? 0
        } else if textField === reorderField {
            currentProduct.reorderLevel = parseIntFrom(text: textField.text) ?? 0
        }
        // Price and cost handled in dedicated handlers to apply currency formatting live
    }
    
    @objc private func priceFieldDidChange(_ textField: UITextField) {
        // Live locale currency formatting
        let raw = textField.text
        if let value = parseDoubleFromCurrency(text: raw) {
            currentProduct.price = value
            // Update display to currency format
            textField.text = currencyFormatter.string(from: NSNumber(value: value)) ?? ""
        } else {
            // Empty or invalid input
            currentProduct.price = 0.0
            textField.text = ""
        }
    }
    
    @objc private func costFieldDidChange(_ textField: UITextField) {
        let raw = textField.text
        if let value = parseDoubleFromCurrency(text: raw) {
            currentProduct.cost = value
            textField.text = currencyFormatter.string(from: NSNumber(value: value)) ?? ""
        } else {
            currentProduct.cost = 0.0
            textField.text = ""
        }
    }
    
    @objc private func taxFieldDidChange(_ textField: UITextField) {
        // Live percent formatting
        let raw = textField.text
        if let value = parseDoubleFromPercent(text: raw) {
            currentProduct.taxRate = value
            // Keep percent visible
            textField.text = value > 0 ? "\(value)%" : ""
        } else {
            currentProduct.taxRate = 0.0
            textField.text = ""
        }
    }
}

// MARK: - UIPickerView DataSource & Delegate

extension ProductEditorController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        categories.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        categories[row]
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let selected = categories[row]
        categoryField.text = selected
        currentProduct.category = selected
        categoryField.resignFirstResponder()
    }
}

// MARK: - UITextViewDelegate

extension ProductEditorController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView === descriptionView {
            currentProduct.description = textView.text
        }
    }
}