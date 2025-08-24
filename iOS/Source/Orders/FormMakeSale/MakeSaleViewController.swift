import UIKit

struct Product {
    let id: String
    let name: String
    let idTag: String?
    let stock: Int
    let unitPrice: Double
    let discountRate: Double
    let msrp: Double
    let brandName: String
}

struct CartItem {
    let product: Product
    var quantity: Int
}

protocol MakeSaleViewModelDelegate: AnyObject {
    func didUpdateProducts()
    func didUpdateCart()
    func didFail(with message: String)
}

protocol MakeSaleViewModelProtocol: AnyObject {
    var delegate: MakeSaleViewModelDelegate? { get set }
    func loadInitialData()
    func refreshAll()
    func onSearchChanged(_ text: String)
    func onSecondCategorySelected(_ name: String?)
    func onThirdCategorySelected(_ name: String?)
    func onBrandSelected(_ name: String?)
    func onVendorSelected(_ name: String?)
    func onUserSelected(_ name: String?)
    func addItemToCart(fromProduct: Product?)
    func removeSelectedCartItem(at index: Int?)
    func placeOrderToSave()
    func getSelectedProduct() -> Product?
    func getProducts() -> [Product]
    func getCart() -> [CartItem]
    func selectProduct(at index: Int)
    func selectCartItem(at index: Int)
    func getSecondCategories() -> [String]
    func getThirdCategories() -> [String]
    func getBrands() -> [String]
    func getVendors() -> [String]
    func getUsers() -> [String]
}

protocol OrdersRepositoryProtocol {
    func saveOrder(_ order: [String: Any], completion: @escaping (Result<Void, Error>) -> Void)
}

struct MockError: Error {
    let message: String
}

class MockOrdersRepository: OrdersRepositoryProtocol {
    func saveOrder(_ order: [String: Any], completion: @escaping (Result<Void, Error>) -> Void) {
        completion(.success(()))
    }
}

protocol MakeSaleViewModelOptionalDepsProtocol: AnyObject {
    var ordersRepository: OrdersRepositoryProtocol? { get set }
}

class SimpleMakeSaleViewModel: MakeSaleViewModelProtocol, MakeSaleViewModelOptionalDepsProtocol {
    weak var delegate: MakeSaleViewModelDelegate?

    private var products: [Product] = []
    private var cart: [CartItem] = []
    private var selectedProductIndex: Int?

    // category data
    private(set) var secondCategories: [String] = [Shared.notSelected, "Electronics", "Home", "Clothing"]
    private(set) var thirdCategories: [String] = [Shared.notSelected, "Sub1", "Sub2"]
    private(set) var brands: [String] = [Shared.notSelected, "BrandX", "BrandY"]
    private(set) var vendors: [String] = [Shared.notSelected]
    private(set) var users: [String] = [Shared.notSelected]

    var ordersRepository: OrdersRepositoryProtocol?

    init(ordersRepository: OrdersRepositoryProtocol? = MockOrdersRepository()) {
        self.ordersRepository = ordersRepository
        // Seed if needed
    }

    func loadInitialData() {
        products = [
            Product(id: "P001", name: "Widget A", idTag: "W-A", stock: 20, unitPrice: 10.0, discountRate: 0.0, msrp: 12.0, brandName: "BrandX"),
            Product(id: "P002", name: "Gadget B", idTag: "G-B", stock: 5, unitPrice: 25.0, discountRate: 0.1, msrp: 30.0, brandName: "BrandY"),
            Product(id: "P003", name: "Device C", idTag: "D-C", stock: 8, unitPrice: 15.0, discountRate: 0.05, msrp: 18.0, brandName: "BrandX")
        ]
        selectedProductIndex = nil
        delegate?.didUpdateProducts()
    }

    func refreshAll() {
        loadInitialData()
        delegate?.didUpdateCart()
    }

    func onSearchChanged(_ text: String) {
        if text.isEmpty {
            loadInitialData()
        } else {
            products = products.filter { $0.name.lowercased().contains(text.lowercased()) }
        }
        delegate?.didUpdateProducts()
    }

    func onSecondCategorySelected(_ name: String?) {
        filterBy(name)
    }

    func onThirdCategorySelected(_ name: String?) {
        filterBy(name)
    }

    func onBrandSelected(_ name: String?) {
        filterBy(name)
    }

    func onVendorSelected(_ name: String?) {
        filterBy(name)
    }

    func onUserSelected(_ name: String?) {
        filterBy(name)
    }

    private func filterBy(_ name: String?) {
        guard let name = name, name != Shared.notSelected else { return }
        products = products.filter { $0.brandName == name || $0.idTag == name || $0.name.contains(name) }
        delegate?.didUpdateProducts()
    }

    func addItemToCart(fromProduct: Product?) {
        guard let p = fromProduct ?? getSelectedProduct() else { return }
        if let idx = cart.firstIndex(where: { $0.product.id == p.id }) {
            cart[idx].quantity += 1
        } else {
            cart.append(CartItem(product: p, quantity: 1))
        }
        delegate?.didUpdateCart()
    }

    func removeSelectedCartItem(at index: Int?) {
        guard let idx = index, idx >= 0, idx < cart.count else { return }
        cart.remove(at: idx)
        delegate?.didUpdateCart()
    }

    func placeOrderToSave() {
        let order = getAllForOrders()
        ordersRepository?.saveOrder(order) { [weak self] result in
            switch result {
            case .success:
                self?.cart.removeAll()
                self?.delegate?.didUpdateCart()
            case .failure(let error):
                self?.delegate?.didFail(with: error.localizedDescription)
            }
        }
    }

    func getAllForOrders() -> [String: Any] {
        var items: [[String: Any]] = []
        for c in cart {
            items.append(["productId": c.product.id, "name": c.product.name, "qty": c.quantity, "price": c.product.unitPrice])
        }
        let order: [String: Any] = ["items": items]
        return order
    }

    func getSelectedProduct() -> Product? {
        if let idx = selectedProductIndex, idx >= 0, idx < products.count {
            return products[idx]
        }
        return nil
    }

    func getProducts() -> [Product] { return products }

    func getCart() -> [CartItem] { return cart }

    func selectProduct(at index: Int) {
        if index >= 0 && index < products.count {
            selectedProductIndex = index
        } else {
            selectedProductIndex = nil
        }
    }

    func selectCartItem(at index: Int) {
        // not used currently
    }

    func getSecondCategories() -> [String] { return secondCategories }
    func getThirdCategories() -> [String] { return thirdCategories }
    func getBrands() -> [String] { return brands }
    func getVendors() -> [String] { return vendors }
    func getUsers() -> [String] { return users }

    private func selectedProduct() -> Product? {
        return getSelectedProduct()
    }

    private var selectedProductIndex: Int?
}

class MakeSaleViewController: UIViewController {
    // UI components
    private let searchTextField = UITextField()
    private let tblProducts = UITableView()
    private let tblCart = UITableView()
    private let lblProductName = UILabel()
    private let lblProductId = UILabel()
    private let lblProductIdTag = UILabel()
    private let lblProductUnitStock = UILabel()
    private let lblProductPerUnitPrice = UILabel()
    private let lblProductDiscountRate = UILabel()
    private let lblProductMSRP = UILabel()
    private let lblBrandName = UILabel()

    private let addItemButton = UIButton(type: .system)
    private let deleteItemButton = UIButton(type: .system)
    private let placeOrderButton = UIButton(type: .system)
    private let refreshButton = UIButton(type: .system)
    private let cancelSearchButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)

    // Customer/order inputs
    private let tfCustomerName = UITextField()
    private let tfCustomerEmail = UITextField()
    private let tfCustomerPhone = UITextField()
    private let tfCustomerAddress = UITextField()
    private let payDatePicker = UIDatePicker()
    private let pickerPayStatus = UIPickerView()
    private let pickerPayByUser = UIPickerView()
    private let pickerPaymentMethod = UIPickerView()
    private let lblTotalAmount = UILabel()
    private let lblVATAmount = UILabel()

    // Additional category pickers
    private let pickerSecond = UIPickerView()
    private let pickerThird = UIPickerView()
    private let pickerBrand = UIPickerView()
    private let pickerVendor = UIPickerView()
    private let pickerUser = UIPickerView()

    // Data
    private var viewModel: MakeSaleViewModelProtocol = SimpleMakeSaleViewModel()
    private var payStatusData: [String] = []
    private var payByUsersData: [String] = []
    private var paymentMethodData: [String] = []

    private var secondCategoriesData: [String] = []
    private var thirdCategoriesData: [String] = []
    private var brandsData: [String] = []
    private var vendorsData: [String] = []
    private var usersData: [String] = []

    // Selected product / cart
    // No duplicate selectedProductIndex in VC; rely on viewModel for data
    private var selectedProductIndex: Int? {
        didSet {
            updateProductDetailUI()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        (viewModel as? SimpleMakeSaleViewModel) // ensure concrete type if needed
        viewModel.delegate = self
        viewModel.loadInitialData()
        payStatusData = [Shared.notSelected, "Unpaid", "Paid", "Cancelled"]
        payByUsersData = [Shared.notSelected, "User1", "User2"]
        paymentMethodData = [Shared.notSelected, "Credit Card", "Cash", "Bank Transfer"]

        // Initialize category data from VM
        secondCategoriesData = (viewModel.getSecondCategories())
        thirdCategoriesData = (viewModel.getThirdCategories())
        brandsData = (viewModel.getBrands())
        vendorsData = (viewModel.getVendors())
        usersData = (viewModel.getUsers())

        // Configure pickers
        pickerSecond.dataSource = self
        pickerSecond.delegate = self
        pickerThird.dataSource = self
        pickerThird.delegate = self
        pickerBrand.dataSource = self
        pickerBrand.delegate = self
        pickerVendor.dataSource = self
        pickerVendor.delegate = self
        pickerUser.dataSource = self
        pickerUser.delegate = self

        pickerPayStatus.dataSource = self
        pickerPayStatus.delegate = self
        pickerPayByUser.dataSource = self
        pickerPayByUser.delegate = self
        pickerPaymentMethod.dataSource = self
        pickerPaymentMethod.delegate = self
    }

    private func localized(_ key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        // search field
        searchTextField.placeholder = localized("Search products")
        searchTextField.borderStyle = .roundedRect
        searchTextField.addTarget(self, action: #selector(onSearchTextChanged), for: .editingChanged)

        cancelSearchButton.setTitle(localized("Cancel Search"), for: .normal)
        cancelSearchButton.addTarget(self, action: #selector(onCancelSearch), for: .touchUpInside)

        refreshButton.setTitle(localized("Refresh"), for: .normal)
        refreshButton.addTarget(self, action: #selector(onRefresh), for: .touchUpInside)

        addItemButton.setTitle(localized("Add Item"), for: .normal)
        addItemButton.addTarget(self, action: #selector(onAddItem), for: .touchUpInside)

        deleteItemButton.setTitle(localized("Delete Item"), for: .normal)
        deleteItemButton.addTarget(self, action: #selector(onDeleteItem), for: .touchUpInside)

        placeOrderButton.setTitle(localized("Place Order"), for: .normal)
        placeOrderButton.addTarget(self, action: #selector(onPlaceOrder), for: .touchUpInside)

        cancelButton.setTitle(localized("Cancel"), for: .normal)
        cancelButton.addTarget(self, action: #selector(onCancel), for: .touchUpInside)

        // detail labels
        [lblProductName, lblProductId, lblProductIdTag, lblProductUnitStock, lblProductPerUnitPrice, lblProductDiscountRate, lblProductMSRP, lblBrandName].forEach {
            $0.font = UIFont.systemFont(ofSize: 14)
            $0.textColor = .label
        }

        // cart tables
        tblProducts.register(UITableViewCell.self, forCellReuseIdentifier: "ProductCell")
        tblCart.register(UITableViewCell.self, forCellReuseIdentifier: "CartCell")
        tblProducts.dataSource = self
        tblProducts.delegate = self
        tblCart.dataSource = self
        tblCart.delegate = self

        // customer fields
        tfCustomerName.placeholder = localized("Customer Name")
        tfCustomerEmail.placeholder = localized("Customer Email")
        tfCustomerPhone.placeholder = localized("Customer Phone")
        tfCustomerAddress.placeholder = localized("Customer Address")

        // layout
        let productStack = UIStackView(arrangedSubviews: [tblProducts])
        productStack.axis = .vertical
        productStack.distribution = .fill
        productStack.translatesAutoresizingMaskIntoConstraints = false

        let cartStack = UIStackView(arrangedSubviews: [tblCart])
        cartStack.axis = .vertical
        cartStack.distribution = .fill
        cartStack.translatesAutoresizingMaskIntoConstraints = false

        let tablesStack = UIStackView(arrangedSubviews: [productStack, cartStack])
        tablesStack.axis = .horizontal
        tablesStack.distribution = .fillEqually
        tablesStack.spacing = 8
        tablesStack.translatesAutoresizingMaskIntoConstraints = false

        let detailStack = UIStackView(arrangedSubviews: [
            lblProductName, lblProductId, lblProductIdTag, lblProductUnitStock, lblProductPerUnitPrice, lblProductDiscountRate, lblProductMSRP, lblBrandName
        ])
        detailStack.axis = .vertical
        detailStack.spacing = 4
        detailStack.translatesAutoresizingMaskIntoConstraints = false

        let categoryStack = UIStackView(arrangedSubviews: [
            pickerSecond, pickerThird, pickerBrand, pickerVendor, pickerUser
        ])
        categoryStack.axis = .vertical
        categoryStack.spacing = 6
        categoryStack.translatesAutoresizingMaskIntoConstraints = false

        let actionsStack = UIStackView(arrangedSubviews: [addItemButton, deleteItemButton, placeOrderButton, refreshButton, cancelSearchButton, cancelButton])
        actionsStack.axis = .horizontal
        actionsStack.distribution = .fillEqually
        actionsStack.spacing = 8
        actionsStack.translatesAutoresizingMaskIntoConstraints = false

        // customer stack
        let customerStack = UIStackView(arrangedSubviews: [tfCustomerName, tfCustomerEmail, tfCustomerPhone, tfCustomerAddress, payDatePicker, pickerPayStatus, pickerPayByUser, pickerPaymentMethod])
        customerStack.axis = .vertical
        customerStack.spacing = 6
        customerStack.translatesAutoresizingMaskIntoConstraints = false

        let totalStack = UIStackView(arrangedSubviews: [lblTotalAmount, lblVATAmount])
        totalStack.axis = .horizontal
        totalStack.spacing = 8
        totalStack.translatesAutoresizingMaskIntoConstraints = false

        let rootStack = UIStackView(arrangedSubviews: [searchTextField, tablesStack, detailStack, categoryStack, customerStack, totalStack, actionsStack])
        rootStack.axis = .vertical
        rootStack.spacing = 8
        rootStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(rootStack)

        // constraints
        NSLayoutConstraint.activate([
            rootStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),
            rootStack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 8),
            rootStack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -8),
            rootStack.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),
            tblProducts.heightAnchor.constraint(equalToConstant: 200),
            tblCart.heightAnchor.constraint(equalToConstant: 200)
        ])
    }

    @objc private func onSearchTextChanged() {
        let text = searchTextField.text ?? ""
        viewModel.onSearchChanged(text)
        tblProducts.reloadData()
    }

    @objc private func onCancelSearch() {
        searchTextField.text = ""
        viewModel.onSearchChanged("")
        tblProducts.reloadData()
    }

    @objc private func onRefresh() {
        viewModel.refreshAll()
    }

    @objc private func onAddItem() {
        let prod = viewModel.getSelectedProduct()
        viewModel.addItemToCart(fromProduct: prod)
        tblCart.reloadData()
        updateTotalsUI()
    }

    @objc private func onDeleteItem() {
        let index = tblCart.indexPathForSelectedRow?.row
        if index == nil {
            let title = localized("No Selection")
            let message = localized("Please select a cart item to delete.")
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: localized("OK"), style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        viewModel.removeSelectedCartItem(at: index)
        tblCart.reloadData()
        updateTotalsUI()
    }

    @objc private func onPlaceOrder() {
        viewModel.placeOrderToSave()
        tblCart.reloadData()
        updateTotalsUI()
        tblProducts.reloadData()
    }

    @objc private func onCancel() {
        self.dismiss(animated: true, completion: nil)
    }

    private func updateProductDetailUI() {
        if let p = viewModel.getSelectedProduct() {
            lblProductName.text = "Name: \(p.name)"
            lblProductId.text = "Id: \(p.id)"
            lblProductIdTag.text = "Tag: \(p.idTag ?? "")"
            lblProductUnitStock.text = "Stock: \(p.stock)"
            lblProductPerUnitPrice.text = String(format: "Price: %.2f", p.unitPrice)
            lblProductDiscountRate.text = String(format: "Discount: %.2f%%", p.discountRate * 100)
            lblProductMSRP.text = String(format: "MSRP: %.2f", p.msrp)
            lblBrandName.text = "Brand: \(p.brandName)"
        } else {
            lblProductName.text = "Name: "
            lblProductId.text = "Id: "
            lblProductIdTag.text = "Tag: "
            lblProductUnitStock.text = "Stock: "
            lblProductPerUnitPrice.text = "Price: "
            lblProductDiscountRate.text = "Discount: "
            lblProductMSRP.text = "MSRP: "
            lblBrandName.text = "Brand: "
        }
    }

    private func updateTotalsUI() {
        let cart = viewModel.getCart()
        let total = cart.reduce(0.0) { acc, item in
            acc + Double(item.quantity) * item.product.unitPrice
        }
        let vat = total * 0.1
        lblTotalAmount.text = String(format: "Total: %.2f", total)
        lblVATAmount.text = String(format: "VAT: %.2f", vat)
    }
}

extension MakeSaleViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == tblProducts {
            return viewModel.getProducts().count
        } else {
            return viewModel.getCart().count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == tblProducts {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProductCell", for: indexPath)
            let p = viewModel.getProducts()[indexPath.row]
            cell.textLabel?.text = "\(p.name) - \(p.brandName) (\(p.stock))"
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "CartCell", for: indexPath)
            let c = viewModel.getCart()[indexPath.row]
            cell.textLabel?.text = "\(c.product.name) x\(c.quantity) - \(c.product.unitPrice) each"
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == tblProducts {
            selectedProductIndex = indexPath.row
            viewModel.selectProduct(at: indexPath.row)
            updateProductDetailUI()
        } else {
            // cart item selected; could enable editing
        }
    }
}

extension MakeSaleViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        switch pickerView {
        case pickerSecond:
            return secondCategoriesData.count
        case pickerThird:
            return thirdCategoriesData.count
        case pickerBrand:
            return brandsData.count
        case pickerVendor:
            return vendorsData.count
        case pickerUser:
            return usersData.count
        case pickerPayStatus:
            return payStatusData.count
        case pickerPayByUser:
            return payByUsersData.count
        case pickerPaymentMethod:
            return paymentMethodData.count
        default:
            return 0
        }
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        switch pickerView {
        case pickerSecond:
            return secondCategoriesData[row]
        case pickerThird:
            return thirdCategoriesData[row]
        case pickerBrand:
            return brandsData[row]
        case pickerVendor:
            return vendorsData[row]
        case pickerUser:
            return usersData[row]
        case pickerPayStatus:
            return payStatusData[row]
        case pickerPayByUser:
            return payByUsersData[row]
        case pickerPaymentMethod:
            return paymentMethodData[row]
        default:
            return nil
        }
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch pickerView {
        case pickerSecond:
            let name = secondCategoriesData[row]
            viewModel.onSecondCategorySelected(name != Shared.notSelected ? name : nil)
            tblProducts.reloadData()
        case pickerThird:
            let name = thirdCategoriesData[row]
            viewModel.onThirdCategorySelected(name != Shared.notSelected ? name : nil)
            tblProducts.reloadData()
        case pickerBrand:
            let name = brandsData[row]
            viewModel.onBrandSelected(name != Shared.notSelected ? name : nil)
            tblProducts.reloadData()
        case pickerVendor:
            let name = vendorsData[row]
            viewModel.onVendorSelected(name != Shared.notSelected ? name : nil)
            tblProducts.reloadData()
        case pickerUser:
            let name = usersData[row]
            viewModel.onUserSelected(name != Shared.notSelected ? name : nil)
            tblProducts.reloadData()
        case pickerPayStatus:
            break
        case pickerPayByUser:
            break
        case pickerPaymentMethod:
            break
        default:
            break
        }
        // Update category data in case the underlying lists changed
        secondCategoriesData = viewModel.getSecondCategories()
        thirdCategoriesData = viewModel.getThirdCategories()
        brandsData = viewModel.getBrands()
        vendorsData = viewModel.getVendors()
        usersData = viewModel.getUsers()

        pickerSecond.reloadAllComponents()
        pickerThird.reloadAllComponents()
        pickerBrand.reloadAllComponents()
        pickerVendor.reloadAllComponents()
        pickerUser.reloadAllComponents()
    }
}

extension MakeSaleViewController: MakeSaleViewModelDelegate {
    func didUpdateProducts() {
        tblProducts.reloadData()
        updateProductDetailUI()
        // refresh category data if updated
        secondCategoriesData = viewModel.getSecondCategories()
        thirdCategoriesData = viewModel.getThirdCategories()
        brandsData = viewModel.getBrands()
        vendorsData = viewModel.getVendors()
        usersData = viewModel.getUsers()
        pickerSecond.reloadAllComponents()
        pickerThird.reloadAllComponents()
        pickerBrand.reloadAllComponents()
        pickerVendor.reloadAllComponents()
        pickerUser.reloadAllComponents()
    }

    func didUpdateCart() {
        tblCart.reloadData()
        updateTotalsUI()
    }

    func didFail(with message: String) {
        let alert = UIAlertController(title: localized("Error"), message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: localized("OK"), style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

struct Shared {
    static let notSelected = "--Not Selected--"
}