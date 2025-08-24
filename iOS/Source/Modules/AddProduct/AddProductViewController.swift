import UIKit

class AddProductViewController: UIViewController, UIPickerViewDataSource, UIPickerViewDelegate, UITableViewDataSource, UITableViewDelegate {
    
    // UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    private let nameLabel = UILabel()
    private let nameTextField = UITextField()
    
    private let skuLabel = UILabel()
    private let skuTextField = UITextField()
    
    private let categoryLabel = UILabel()
    private let categoryPicker = UIPickerView()
    
    private let priceLabel = UILabel()
    private let priceTextField = UITextField()
    
    private let quantityLabel = UILabel()
    private let quantityTextField = UITextField()
    
    private let vendorLabel = UILabel()
    private let vendorPicker = UIPickerView()
    
    private let metadataSectionLabel = UILabel()
    private let metadataKeyTextField = UITextField()
    private let metadataValueTextField = UITextField()
    private let addMetadataButton = UIButton(type: .system)
    private let metadataTableView = UITableView()
    
    private let saveButton = UIButton(type: .system)
    
    // Data
    private var categories: [Category] = []
    private var vendors: [Vendor] = []
    
    // Metadata storage
    private var metadataDictionary: [String: String] = [:]
    private var metadataKeys: [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Add Product"
        
        // Load repositories
        let container = DependencyContainer.shared
        categories = container.categoriesRepo.fetchCategories()
        vendors = container.vendorsRepo.fetchVendors()
        
        setupUI()
        setupConstraints()
        categoryPicker.dataSource = self
        categoryPicker.delegate = self
        vendorPicker.dataSource = self
        vendorPicker.delegate = self
        
        metadataSectionLabel.text = "Metadata (optional)"
        metadataTableView.dataSource = self
        metadataTableView.delegate = self
        metadataTableView.register(UITableViewCell.self, forCellReuseIdentifier: "MetadataCell")
    }
    
    // UI Setup
    private func setupUI() {
        // Configure text fields
        nameTextField.borderStyle = .roundedRect
        skuTextField.borderStyle = .roundedRect
        priceTextField.borderStyle = .roundedRect
        priceTextField.keyboardType = .decimalPad
        quantityTextField.borderStyle = .roundedRect
        quantityTextField.keyboardType = .numberPad
        
        // Labels
        nameLabel.text = "Product Name"
        skuLabel.text = "SKU"
        categoryLabel.text = "Category"
        priceLabel.text = "Price"
        quantityLabel.text = "Quantity"
        vendorLabel.text = "Vendor"
        
        // Metadata inputs
        metadataKeyTextField.placeholder = "Metadata key"
        metadataValueTextField.placeholder = "Metadata value"
        addMetadataButton.setTitle("Add Metadata", for: .normal)
        addMetadataButton.addTarget(self, action: #selector(addMetadataTapped), for: .touchUpInside)
        
        // Save button
        saveButton.setTitle("Save", for: .normal)
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        saveButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 18)
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        [
            nameLabel, nameTextField,
            skuLabel, skuTextField,
            categoryLabel, categoryPicker,
            priceLabel, priceTextField,
            quantityLabel, quantityTextField,
            vendorLabel, vendorPicker,
            metadataSectionLabel,
            metadataKeyTextField, metadataValueTextField, addMetadataButton,
            metadataTableView,
            saveButton
        ].forEach { contentView.addSubview($0) }
        
        // Accessibility
        nameTextField.placeholder = "Enter product name"
        skuTextField.placeholder = "Enter SKU"
        priceTextField.placeholder = "0.0"
        quantityTextField.placeholder = "0"
        
        // Styling
        [nameLabel, skuLabel, categoryLabel, priceLabel, quantityLabel, vendorLabel].forEach { lbl in
            lbl.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
            lbl.textColor = .label
        }
        
        metadataSectionLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        metadataSectionLabel.textColor = .label
        metadataKeyTextField.borderStyle = .roundedRect
        metadataValueTextField.borderStyle = .roundedRect
        metadataTableView.layer.borderWidth = 1
        metadataTableView.layer.borderColor = UIColor.separator.cgColor
        metadataTableView.layer.cornerRadius = 8
        metadataTableView.isScrollEnabled = true
    }
    
    private func setupConstraints() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        skuLabel.translatesAutoresizingMaskIntoConstraints = false
        skuTextField.translatesAutoresizingMaskIntoConstraints = false
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        categoryPicker.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        priceTextField.translatesAutoresizingMaskIntoConstraints = false
        quantityLabel.translatesAutoresizingMaskIntoConstraints = false
        quantityTextField.translatesAutoresizingMaskIntoConstraints = false
        vendorLabel.translatesAutoresizingMaskIntoConstraints = false
        vendorPicker.translatesAutoresizingMaskIntoConstraints = false
        metadataSectionLabel.translatesAutoresizingMaskIntoConstraints = false
        metadataKeyTextField.translatesAutoresizingMaskIntoConstraints = false
        metadataValueTextField.translatesAutoresizingMaskIntoConstraints = false
        addMetadataButton.translatesAutoresizingMaskIntoConstraints = false
        metadataTableView.translatesAutoresizingMaskIntoConstraints = false
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        let margins = view.layoutMarginsGuide
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Name
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            nameLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            nameLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            nameTextField.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
            nameTextField.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            nameTextField.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            nameTextField.heightAnchor.constraint(equalToConstant: 40),
            
            // SKU
            skuLabel.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 16),
            skuLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            skuLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            skuTextField.topAnchor.constraint(equalTo: skuLabel.bottomAnchor, constant: 6),
            skuTextField.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            skuTextField.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            skuTextField.heightAnchor.constraint(equalToConstant: 40),
            
            // Category
            categoryLabel.topAnchor.constraint(equalTo: skuTextField.bottomAnchor, constant: 16),
            categoryLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            categoryLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            categoryPicker.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 6),
            categoryPicker.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            categoryPicker.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            categoryPicker.heightAnchor.constraint(equalToConstant: 120),
            
            // Price
            priceLabel.topAnchor.constraint(equalTo: categoryPicker.bottomAnchor, constant: 16),
            priceLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            priceLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            priceTextField.topAnchor.constraint(equalTo: priceLabel.bottomAnchor, constant: 6),
            priceTextField.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            priceTextField.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            priceTextField.heightAnchor.constraint(equalToConstant: 40),
            
            // Quantity
            quantityLabel.topAnchor.constraint(equalTo: priceTextField.bottomAnchor, constant: 16),
            quantityLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            quantityLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            quantityTextField.topAnchor.constraint(equalTo: quantityLabel.bottomAnchor, constant: 6),
            quantityTextField.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            quantityTextField.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            quantityTextField.heightAnchor.constraint(equalToConstant: 40),
            
            // Vendor
            vendorLabel.topAnchor.constraint(equalTo: quantityTextField.bottomAnchor, constant: 16),
            vendorLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            vendorLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            vendorPicker.topAnchor.constraint(equalTo: vendorLabel.bottomAnchor, constant: 6),
            vendorPicker.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            vendorPicker.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            vendorPicker.heightAnchor.constraint(equalToConstant: 120),
            
            // Metadata
            metadataSectionLabel.topAnchor.constraint(equalTo: vendorPicker.bottomAnchor, constant: 16),
            metadataSectionLabel.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            metadataSectionLabel.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            
            metadataKeyTextField.topAnchor.constraint(equalTo: metadataSectionLabel.bottomAnchor, constant: 8),
            metadataKeyTextField.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            metadataKeyTextField.widthAnchor.constraint(equalTo: margins.widthAnchor, multiplier: 0.45),
            metadataKeyTextField.heightAnchor.constraint(equalToConstant: 40),
            
            metadataValueTextField.topAnchor.constraint(equalTo: metadataSectionLabel.bottomAnchor, constant: 8),
            metadataValueTextField.leadingAnchor.constraint(equalTo: metadataKeyTextField.trailingAnchor, constant: 8),
            metadataValueTextField.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            metadataValueTextField.heightAnchor.constraint(equalToConstant: 40),
            
            addMetadataButton.topAnchor.constraint(equalTo: metadataKeyTextField.bottomAnchor, constant: 8),
            addMetadataButton.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            addMetadataButton.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            addMetadataButton.heightAnchor.constraint(equalToConstant: 40),
            
            metadataTableView.topAnchor.constraint(equalTo: addMetadataButton.bottomAnchor, constant: 8),
            metadataTableView.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            metadataTableView.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            metadataTableView.heightAnchor.constraint(equalToConstant: 120),
            
            // Save
            saveButton.topAnchor.constraint(equalTo: metadataTableView.bottomAnchor, constant: 16),
            saveButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            saveButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    // UIPickerView DataSource & Delegate
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == categoryPicker {
            return categories.count
        } else {
            return vendors.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == categoryPicker {
            return categories[row].name
        } else {
            return vendors[row].name
        }
    }
    
    // Metadata actions
    @objc private func addMetadataTapped() {
        guard let key = metadataKeyTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else {
            showAlert(title: "Validation", message: "Metadata key cannot be empty.")
            return
        }
        guard let value = metadataValueTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) else {
            showAlert(title: "Validation", message: "Metadata value cannot be empty.")
            return
        }
        if let existingIndex = metadataKeys.firstIndex(of: key) {
            metadataDictionary[key] = value
            metadataKeys[existingIndex] = key
        } else {
            metadataKeys.append(key)
            metadataDictionary[key] = value
        }
        metadataTableView.reloadData()
        metadataKeyTextField.text = ""
        metadataValueTextField.text = ""
    }
    
    // UITableViewDataSource for metadata
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return metadataKeys.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MetadataCell", for: indexPath)
        let key = metadataKeys[indexPath.row]
        let value = metadataDictionary[key] ?? ""
        cell.textLabel?.text = "\(key): \(value)"
        return cell
    }
    
    // Enable row deletion for metadata
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let keyToRemove = metadataKeys[indexPath.row]
            metadataKeys.remove(at: indexPath.row)
            metadataDictionary.removeValue(forKey: keyToRemove)
            metadataTableView.deleteRows(at: [indexPath], with: .automatic)
        }
    }
    
    // Save action
    @objc private func saveButtonTapped() {
        // Validate required fields
        guard let name = nameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            showAlert(title: "Validation", message: "Product name is required.")
            return
        }
        guard let sku = skuTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !sku.isEmpty else {
            showAlert(title: "Validation", message: "SKU is required.")
            return
        }
        guard categories.indices.contains(categoryPicker.selectedRow(inComponent: 0)) else {
            showAlert(title: "Validation", message: "Please select a category.")
            return
        }
        let category = categories[categoryPicker.selectedRow(inComponent: 0)]
        guard let priceText = priceTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !priceText.isEmpty, let price = Double(priceText), price >= 0 else {
            showAlert(title: "Validation", message: "Please enter a valid price.")
            return
        }
        guard let quantityText = quantityTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines), !quantityText.isEmpty, let quantity = Int(quantityText), quantity >= 0 else {
            showAlert(title: "Validation", message: "Please enter a valid quantity.")
            return
        }
        guard vendors.indices.contains(vendorPicker.selectedRow(inComponent: 0)) else {
            showAlert(title: "Validation", message: "Please select a vendor.")
            return
        }
        let vendor = vendors[vendorPicker.selectedRow(inComponent: 0)]
        
        // Unique SKU check (streamlined)
        let container = DependencyContainer.shared
        if let existing = container.productsRepo.findBySku(sku) {
            // If exists, fail validation
            if existing.sku.caseInsensitiveCompare(sku) == .orderedSame {
                showAlert(title: "Validation", message: "SKU already exists. Please use a unique SKU.")
                return
            }
        }
        
        // Map to domain model
        let metadataToPersist = metadataDictionary.isEmpty ? nil : metadataDictionary
        let product = FillEntity.mapProduct(name: name, sku: sku, categoryId: category.id, price: price, quantity: quantity, vendorId: vendor.id, metadata: metadataToPersist)
        
        // Persist
        let success = container.productsRepo.insert(product)
        if success {
            // Refresh KPI and notify module
            container.moduleCoordinator.refreshKPIs()
            // Notify product lists to refresh
            NotificationCenter.default.post(name: Notification.Name("ProductListShouldRefresh"), object: nil)
            // Show success and dismiss
            let alert = UIAlertController(title: "Success", message: "Product has been saved.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                self.dismissOrPop()
            }))
            present(alert, animated: true, completion: nil)
        } else {
            showAlert(title: "Error", message: "Failed to save product. Please try again.")
        }
    }
    
    private func dismissOrPop() {
        if let nav = self.navigationController {
            if nav.viewControllers.first == self {
                self.dismiss(animated: true, completion: nil)
            } else {
                nav.popViewController(animated: true)
            }
        } else {
            self.dismiss(animated: true, completion: nil)
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}