import UIKit

protocol FinalPojectCoordinator: AnyObject {
    func dismissMakeSale()
}

@objc protocol FinalPojectFormMakeSaleViewModelDelegate: AnyObject {
    func didUpdateProducts(_ products: [FinalPojectProduct])
    func didUpdateCart(_ cart: [FinalPojectOrderDetail])
    func didUpdateSelectedProduct(_ product: FinalPojectProduct?)
    func didUpdateTotals(subTotal: Double, vat: Double, grandTotal: Double)
    func didEncounterError(_ message: String)
    func didPlaceOrderSuccess()
    func didPlaceOrderFailure(_ message: String)
}

class FinalPojectFormMakeSaleViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, FinalPojectFormMakeSaleViewModelDelegate {

    // MARK: - Dependencies
    var viewModel: FinalPojectFormMakeSaleViewModel!
    weak var coordinator: FinalPojectCoordinator?

    // MARK: - UI Elements

    // Search and actions
    private let searchTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Search products", comment: "Search placeholder")
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let refreshButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Refresh", comment: "Refresh"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let cancelSearchButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Clear", comment: "Clear search"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // Filters
    private let secondFilterControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Second 1", "Second 2", "Second 3"])
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let thirdFilterControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Third A", "Third B", "Third C"])
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let brandFilterControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Brand X", "Brand Y", "Brand Z"])
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    private let vendorFilterControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Vendor 1", "Vendor 2", "Vendor 3"])
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()

    // Tables
    private let productsTableView: UITableView = {
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.rowHeight = 44
        return tv
    }()

    private let cartTableView: UITableView = {
        let tv = UITableView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.rowHeight = 44
        return tv
    }()

    // Product detail fields (read-only)
    private let productNameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Product Name", comment: "Product name")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productIdTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Product ID", comment: "Product ID")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productIdTagTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Product ID Tag", comment: "Product ID Tag")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productUnitStockTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Stock", comment: "Stock")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productPerUnitPriceTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Unit Price", comment: "Unit Price")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productDiscountRateTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Discount %", comment: "Discount")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let productMSRPTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("MSRP", comment: "MSRP")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let brandNameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Brand", comment: "Brand")
        tf.borderStyle = .roundedRect
        tf.isUserInteractionEnabled = false
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    // Customer/Order fields
    private let customerNameTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Customer Name", comment: "Customer Name")
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let customerPhoneTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Customer Phone", comment: "Customer Phone")
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let orderNoteTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = NSLocalizedString("Order Note", comment: "Order Note")
        tf.borderStyle = .roundedRect
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    // Actions
    private let addItemButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Add Item", comment: "Add item"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let deleteItemButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Delete Item", comment: "Delete item"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let placeOrderButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Place Order", comment: "Place order"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    private let cancelButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle(NSLocalizedString("Cancel", comment: "Cancel"), for: .normal)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    // Data
    private var products: [FinalPojectProduct] = []
    private var cartItems: [FinalPojectOrderDetail] = []
    private var selectedProduct: FinalPojectProduct?

    private var selectedProductIndexPath: IndexPath?
    private var selectedCartIndexPath: IndexPath?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupUI()
        bindViewModel()
        viewModel.loadInitialData()
    }

    // MARK: - Setup

    private func setupUI() {
        // Add subviews
        let topStack = UIStackView(arrangedSubviews: [searchTextField, refreshButton, cancelSearchButton])
        topStack.axis = .horizontal
        topStack.spacing = 8
        topStack.distribution = .fillProportionally
        topStack.translatesAutoresizingMaskIntoConstraints = false

        let filtersStack = UIStackView(arrangedSubviews: [secondFilterControl, thirdFilterControl, brandFilterControl, vendorFilterControl])
        filtersStack.axis = .horizontal
        filtersStack.spacing = 8
        filtersStack.distribution = .fillEqually
        filtersStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(topStack)
        view.addSubview(filtersStack)
        view.addSubview(productsTableView)
        view.addSubview(cartTableView)

        view.addSubview(productNameTextField)
        view.addSubview(productIdTextField)
        view.addSubview(productIdTagTextField)
        view.addSubview(productUnitStockTextField)
        view.addSubview(productPerUnitPriceTextField)
        view.addSubview(productDiscountRateTextField)
        view.addSubview(productMSRPTextField)
        view.addSubview(brandNameTextField)

        view.addSubview(customerNameTextField)
        view.addSubview(customerPhoneTextField)
        view.addSubview(orderNoteTextField)

        view.addSubview(addItemButton)
        view.addSubview(deleteItemButton)
        view.addSubview(placeOrderButton)
        view.addSubview(cancelButton)

        // Constraints
        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            topStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            topStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            topStack.heightAnchor.constraint(equalToConstant: 40),

            filtersStack.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 8),
            filtersStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            filtersStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            filtersStack.heightAnchor.constraint(equalToConstant: 40),

            productsTableView.topAnchor.constraint(equalTo: filtersStack.bottomAnchor, constant: 8),
            productsTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productsTableView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.48),
            productsTableView.heightAnchor.constraint(equalToConstant: 180),

            cartTableView.topAnchor.constraint(equalTo: filtersStack.bottomAnchor, constant: 8),
            cartTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            cartTableView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.48),
            cartTableView.heightAnchor.constraint(equalToConstant: 180),

            productNameTextField.topAnchor.constraint(equalTo: productsTableView.bottomAnchor, constant: 8),
            productNameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productNameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productNameTextField.heightAnchor.constraint(equalToConstant: 34),

            productIdTextField.topAnchor.constraint(equalTo: productNameTextField.bottomAnchor, constant: 6),
            productIdTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productIdTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productIdTextField.heightAnchor.constraint(equalToConstant: 34),

            productIdTagTextField.topAnchor.constraint(equalTo: productIdTextField.bottomAnchor, constant: 6),
            productIdTagTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productIdTagTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productIdTagTextField.heightAnchor.constraint(equalToConstant: 34),

            productUnitStockTextField.topAnchor.constraint(equalTo: productIdTagTextField.bottomAnchor, constant: 6),
            productUnitStockTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productUnitStockTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productUnitStockTextField.heightAnchor.constraint(equalToConstant: 34),

            productPerUnitPriceTextField.topAnchor.constraint(equalTo: productUnitStockTextField.bottomAnchor, constant: 6),
            productPerUnitPriceTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productPerUnitPriceTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productPerUnitPriceTextField.heightAnchor.constraint(equalToConstant: 34),

            productDiscountRateTextField.topAnchor.constraint(equalTo: productPerUnitPriceTextField.bottomAnchor, constant: 6),
            productDiscountRateTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productDiscountRateTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productDiscountRateTextField.heightAnchor.constraint(equalToConstant: 34),

            productMSRPTextField.topAnchor.constraint(equalTo: productDiscountRateTextField.bottomAnchor, constant: 6),
            productMSRPTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            productMSRPTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            productMSRPTextField.heightAnchor.constraint(equalToConstant: 34),

            brandNameTextField.topAnchor.constraint(equalTo: productMSRPTextField.bottomAnchor, constant: 6),
            brandNameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            brandNameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            brandNameTextField.heightAnchor.constraint(equalToConstant: 34),

            customerNameTextField.topAnchor.constraint(equalTo: brandNameTextField.bottomAnchor, constant: 8),
            customerNameTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            customerNameTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            customerNameTextField.heightAnchor.constraint(equalToConstant: 34),

            customerPhoneTextField.topAnchor.constraint(equalTo: customerNameTextField.bottomAnchor, constant: 6),
            customerPhoneTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            customerPhoneTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            customerPhoneTextField.heightAnchor.constraint(equalToConstant: 34),

            orderNoteTextField.topAnchor.constraint(equalTo: customerPhoneTextField.bottomAnchor, constant: 6),
            orderNoteTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            orderNoteTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            orderNoteTextField.heightAnchor.constraint(equalToConstant: 34),

            addItemButton.topAnchor.constraint(equalTo: orderNoteTextField.bottomAnchor, constant: 8),
            addItemButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            addItemButton.widthAnchor.constraint(equalToConstant: 120),
            addItemButton.heightAnchor.constraint(equalToConstant: 40),

            deleteItemButton.topAnchor.constraint(equalTo: orderNoteTextField.bottomAnchor, constant: 8),
            deleteItemButton.leadingAnchor.constraint(equalTo: addItemButton.trailingAnchor, constant: 8),
            deleteItemButton.widthAnchor.constraint(equalToConstant: 120),
            deleteItemButton.heightAnchor.constraint(equalToConstant: 40),

            placeOrderButton.topAnchor.constraint(equalTo: orderNoteTextField.bottomAnchor, constant: 8),
            placeOrderButton.leadingAnchor.constraint(equalTo: deleteItemButton.trailingAnchor, constant: 8),
            placeOrderButton.widthAnchor.constraint(equalToConstant: 140),
            placeOrderButton.heightAnchor.constraint(equalToConstant: 40),

            cancelButton.topAnchor.constraint(equalTo: orderNoteTextField.bottomAnchor, constant: 8),
            cancelButton.leadingAnchor.constraint(equalTo: placeOrderButton.trailingAnchor, constant: 8),
            cancelButton.widthAnchor.constraint(equalToConstant: 100),
            cancelButton.heightAnchor.constraint(equalToConstant: 40),
        ])

        // Actions
        searchTextField.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)
        secondFilterControl.addTarget(self, action: #selector(secondFilterChanged(_:)), for: .valueChanged)
        thirdFilterControl.addTarget(self, action: #selector(thirdFilterChanged(_:)), for: .valueChanged)
        brandFilterControl.addTarget(self, action: #selector(brandFilterChanged(_:)), for: .valueChanged)
        vendorFilterControl.addTarget(self, action: #selector(vendorFilterChanged(_:)), for: .valueChanged)

        refreshButton.addTarget(self, action: #selector(refreshButtonTapped), for: .touchUpInside)
        cancelSearchButton.addTarget(self, action: #selector(cancelSearchButtonTapped), for: .touchUpInside)

        addItemButton.addTarget(self, action: #selector(addItemButtonTapped), for: .touchUpInside)
        deleteItemButton.addTarget(self, action: #selector(deleteItemButtonTapped), for: .touchUpInside)
        placeOrderButton.addTarget(self, action: #selector(placeOrderButtonTapped), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)

        // Table setup
        productsTableView.dataSource = self
        productsTableView.delegate = self
        cartTableView.dataSource = self
        cartTableView.delegate = self

        productsTableView.register(UITableViewCell.self, forCellReuseIdentifier: "ProductCell")
        cartTableView.register(UITableViewCell.self, forCellReuseIdentifier: "CartCell")
    }

    // MARK: - Binding

    private func bindViewModel() {
        // The ViewModel is expected to call back via the delegate methods defined above.
        viewModel.delegate = self
    }

    // MARK: - Actions

    @objc private func searchTextChanged(_ sender: UITextField) {
        let text = sender.text ?? ""
        viewModel.filterBySearch(text)
    }

    @objc private func secondFilterChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        viewModel.filterBySecond(index)
    }

    @objc private func thirdFilterChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        viewModel.filterByThird(index)
    }

    @objc private func brandFilterChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        viewModel.filterByBrand(index)
    }

    @objc private func vendorFilterChanged(_ sender: UISegmentedControl) {
        let index = sender.selectedSegmentIndex
        viewModel.filterByVendorName(index)
    }

    @objc private func refreshButtonTapped() {
        viewModel.refreshProductList()
    }

    @objc private func cancelSearchButtonTapped() {
        viewModel.clearSearchAndShowAll()
    }

    @objc private func addItemButtonTapped() {
        viewModel.addSelectedProductToCart()
    }

    @objc private func deleteItemButtonTapped() {
        viewModel.removeSelectedCartItem()
    }

    @objc private func placeOrderButtonTapped() {
        viewModel.attemptPlaceOrder()
    }

    @objc private func cancelButtonTapped() {
        coordinator?.dismissMakeSale()
    }

    // MARK: - UITableViewDataSource & Delegate

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == productsTableView {
            return products.count
        } else {
            return cartItems.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == productsTableView {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProductCell", for: indexPath)
            let product = products[indexPath.row]
            cell.textLabel?.text = product.name
            if selectedProductIndexPath == indexPath {
                cell.accessoryType = .checkmark
            } else {
                cell.accessoryType = .none
            }
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CartCell", for: indexPath)
            let item = cartItems[indexPath.row]
            let productName = products.first(where: { $0.id == item.productId })?.name ?? NSLocalizedString("Unknown Product", comment: "Unknown Product")
            cell.textLabel?.text = "\(productName) × \(item.quantity)"
            if selectedCartIndexPath == indexPath {
                cell.accessoryType = .checkmark
            } else {
                cell.accessoryType = .none
            }
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == productsTableView {
            selectedProductIndexPath = indexPath
            let product = products[indexPath.row]
            selectedProduct = product
            viewModel.selectProduct(product)
            productsTableView.reloadData()
        } else {
            selectedCartIndexPath = indexPath
            // Optional: could set up Delete action or quantity editing
            cartTableView.reloadData()
        }
    }

    // MARK: - ViewModel Delegate Methods

    func didUpdateProducts(_ products: [FinalPojectProduct]) {
        self.products = products
        productsTableView.reloadData()
    }

    func didUpdateCart(_ cart: [FinalPojectOrderDetail]) {
        self.cartItems = cart
        cartTableView.reloadData()
    }

    func didUpdateSelectedProduct(_ product: FinalPojectProduct?) {
        self.selectedProduct = product
        if let p = product {
            productNameTextField.text = p.name
            productIdTextField.text = p.id
            productIdTagTextField.text = p.idTag
            productUnitStockTextField.text = "\(p.unitStock)"
            productPerUnitPriceTextField.text = String(format: "%.2f", p.perUnitPrice)
            productDiscountRateTextField.text = String(format: "%.2f", p.discountRate)
            productMSRPTextField.text = String(format: "%.2f", p.msrp)
            brandNameTextField.text = p.brandName
        } else {
            productNameTextField.text = ""
            productIdTextField.text = ""
            productIdTagTextField.text = ""
            productUnitStockTextField.text = ""
            productPerUnitPriceTextField.text = ""
            productDiscountRateTextField.text = ""
            productMSRPTextField.text = ""
            brandNameTextField.text = ""
        }
    }

    func didUpdateTotals(subTotal: Double, vat: Double, grandTotal: Double) {
        // Update any total labels if present; for now, show an alert if needed
        // For demonstration, we'll update the navigation title with totals
        let totalString = String(format: NSLocalizedString("Total: %.2f, VAT: %.2f, Grand: %.2f", comment: "Totals"), subTotal, vat, grandTotal)
        self.title = totalString
    }

    func didEncounterError(_ message: String) {
        presentAlert(titleKey: "Error", messageKey: message)
    }

    func didPlaceOrderSuccess() {
        presentAlert(titleKey: "Success", messageKey: NSLocalizedString("Order placed successfully.", comment: "Order success")) { [weak self] in
            self?.coordinator?.dismissMakeSale()
        }
    }

    func didPlaceOrderFailure(_ message: String) {
        presentAlert(titleKey: "Error", messageKey: message)
    }

    // MARK: - Helpers

    private func presentAlert(titleKey: String, messageKey: String, completion: (() -> Void)? = nil) {
        let title = NSLocalizedString(titleKey, comment: "Alert title")
        let message = NSLocalizedString(messageKey, comment: "Alert message")
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: NSLocalizedString("OK", comment: "OK"), style: .default) { _ in
            completion?()
        })
        present(alert, animated: true, completion: nil)
    }
}

// MARK: - Placeholder Model Protocols (Assumed to exist in the project)

protocol FinalPojectProduct {
    var id: String { get }
    var name: String { get }
    var idTag: String { get }
    var unitStock: Int { get }
    var perUnitPrice: Double { get }
    var discountRate: Double { get }
    var msrp: Double { get }
    var brandName: String { get }
}

protocol FinalPojectOrderDetail {
    var productId: String { get }
    var quantity: Int { get }
    var unitPrice: Double { get }
}
```