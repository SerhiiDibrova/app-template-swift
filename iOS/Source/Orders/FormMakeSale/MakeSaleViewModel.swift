package MakeSaleViewModel

import Foundation

struct Product {
    let id: String
    let name: String
    let secondCategoryName: String
    let thirdCategoryName: String
    let brandName: String
    let vendorName: String
    let stock: Int
    let msrp: Double
    var unitPrice: Double
    let discountRate: Double
}

struct CartItem {
    let productId: String
    let tag: String
    let name: String
    let brand: String
    let stock: Int
    let msrp: Double
    var unitPrice: Double
    let discountRate: Double
    var quantity: Int
}

struct Order {
    var id: String?
    var payByUserId: String?
    var customerName: String
    var customerPhone: String
    var customerAddress: String
    var date: Date
    var totalAmount: Double
    var orderStatus: String
    var paymentMethod: String
    var barcode: String
    var productId: String?
    var productName: String?
    var productPerUnitPrice: Double?
    var quantity: Int
}

struct Category {
    let id: String
    let name: String
    let level: Int
}

struct Brand {
    let id: String
    let name: String
}

struct Vendor {
    let id: String
    let name: String
}

struct User {
    let id: String
    let name: String
}

protocol ProductRepo {
    func getAll(searchKey: String?, filters: [String: String?]?) -> [Product]
}

protocol OrdersRepo {
    func saveOrders(_ orders: [Order]) -> Bool
}

protocol CategoryRepo {
    func getAllCategories() -> [Category]
}

protocol BrandRepo {
    func getAllBrands() -> [Brand]
}

protocol VendorRepo {
    func getAllVendors() -> [Vendor]
}

protocol UserRepo {
    func getAllUsers() -> [User]
}

protocol MakeSaleViewModelDelegate: AnyObject {
    func didUpdateProducts(_ products: [Product])
    func didUpdateCart(_ cart: [CartItem])
    func didUpdateTotals(total: Double, vat: Double)
    func didLoadInitialDataSuccess()
    func showMessage(_ message: String)
    func didPlaceOrderSuccessfully()
}

class MakeSaleViewModel {
    private let productRepo: ProductRepo
    private let ordersRepo: OrdersRepo
    private let categoryRepo: CategoryRepo
    private let brandRepo: BrandRepo
    private let vendorRepo: VendorRepo
    private let userRepo: UserRepo

    weak var delegate: MakeSaleViewModelDelegate?

    // Data
    private(set) var products: [Product] = []
    private(set) var filteredProducts: [Product] = []
    private(set) var cartItems: [CartItem] = []

    // Filters
    private(set) var secondCategories: [String] = ["--Not Selected--"]
    private(set) var thirdCategories: [String] = ["--Not Selected--"]
    private(set) var brands: [String] = ["--Not Selected--"]
    private(set) var vendors: [String] = ["--Not Selected--"]

    private var selectedSecondCategory: String? = nil
    private var selectedThirdCategory: String? = nil
    private var selectedBrand: String? = nil
    private var selectedVendor: String? = nil

    private var searchKey: String?

    // Customer / Order fields
    var customerName: String = ""
    var customerPhone: String = ""
    var customerAddress: String = ""
    var payByUserId: String? = nil
    var barcode: String = ""
    var orderDate: Date = Date()
    private(set) var totalAmount: Double = 0.0
    private(set) var newVatAmount: Double = 0.0
    var orderStatus: String = "New"
    var paymentMethod: String = ""

    // Users data for potential UI needs
    private(set) var users: [User] = []

    init(productRepo: ProductRepo,
         ordersRepo: OrdersRepo,
         categoryRepo: CategoryRepo,
         brandRepo: BrandRepo,
         vendorRepo: VendorRepo,
         userRepo: UserRepo) {
        self.productRepo = productRepo
        self.ordersRepo = ordersRepo
        self.categoryRepo = categoryRepo
        self.brandRepo = brandRepo
        self.vendorRepo = vendorRepo
        self.userRepo = userRepo
    }

    // MARK: - Data Loading

    func loadInitialData() {
        let allCategories = categoryRepo.getAllCategories()
        let second = allCategories.filter { $0.level == 2 }.map { $0.name }
        let third = allCategories.filter { $0.level == 3 }.map { $0.name }

        secondCategories = ["--Not Selected--"] + second
        thirdCategories = ["--Not Selected--"] + third

        brands = ["--Not Selected--"] + brandRepo.getAllBrands().map { $0.name }
        vendors = ["--Not Selected--"] + vendorRepo.getAllVendors().map { $0.name }

        users = userRepo.getAllUsers()

        populateProductList(searchKey: nil)
        delegate?.didLoadInitialDataSuccess()
    }

    // MARK: - Product Loading & Filtering

    private func normalizedFilterValue(_ value: String?) -> String? {
        guard let v = value, v != "--Not Selected--" else { return nil }
        return v
    }

    private func currentFilters() -> [String: String?] {
        return [
            "SecondCategory": normalizedFilterValue(selectedSecondCategory),
            "ThirdCategory": normalizedFilterValue(selectedThirdCategory),
            "Brand": normalizedFilterValue(selectedBrand),
            "Vendor": normalizedFilterValue(selectedVendor)
        ]
    }

    func populateProductList(searchKey: String?) {
        self.searchKey = searchKey
        let filters = currentFilters()
        let results = productRepo.getAll(searchKey: searchKey, filters: filters)
        self.products = results
        applyFiltersToProducts()
        delegate?.didUpdateProducts(self.filteredProducts)
    }

    func secondCategorySelected(name: String?) {
        selectedSecondCategory = name
        applyFiltersToProductsAndNotify()
    }

    func thirdCategorySelected(name: String?) {
        selectedThirdCategory = name
        applyFiltersToProductsAndNotify()
    }

    func brandSelected(name: String?) {
        selectedBrand = name
        applyFiltersToProductsAndNotify()
    }

    func vendorSelected(name: String?) {
        selectedVendor = name
        applyFiltersToProductsAndNotify()
    }

    private func applyFiltersToProductsAndNotify() {
        applyFiltersToProducts()
        delegate?.didUpdateProducts(self.filteredProducts)
    }

    private func applyFiltersToProducts() {
        var list = products
        if let sec = selectedSecondCategory, sec != "--Not Selected--" {
            list = list.filter { $0.secondCategoryName == sec }
        }
        if let third = selectedThirdCategory, third != "--Not Selected--" {
            list = list.filter { $0.thirdCategoryName == third }
        }
        if let brand = selectedBrand, brand != "--Not Selected--" {
            list = list.filter { $0.brandName == brand }
        }
        if let ven = selectedVendor, ven != "--Not Selected--" {
            list = list.filter { $0.vendorName == ven }
        }
        filteredProducts = list
    }

    // MARK: - Search

    func onSearchChanged(key: String) {
        populateProductList(searchKey: key)
    }

    // MARK: - Cart Management

    func addItemToCart(from product: Product) {
        if let index = cartItems.firstIndex(where: { $0.productId == product.id }) {
            var item = cartItems[index]
            item.quantity += 1
            cartItems[index] = item
        } else {
            let item = CartItem(productId: product.id,
                                tag: product.name,
                                name: product.name,
                                brand: product.brandName,
                                stock: product.stock,
                                msrp: product.msrp,
                                unitPrice: product.unitPrice,
                                discountRate: product.discountRate,
                                quantity: 1)
            cartItems.append(item)
        }
        updatePrice()
        delegate?.didUpdateCart(cartItems)
    }

    func removeSelectedCartItem(index: Int) {
        guard index >= 0 && index < cartItems.count else { return }
        cartItems.remove(at: index)
        updatePrice()
        delegate?.didUpdateCart(cartItems)
    }

    func updateCartItemQuantity(index: Int, quantity: Int) {
        guard index >= 0 && index < cartItems.count else { return }
        var item = cartItems[index]
        item.quantity = max(1, quantity)
        cartItems[index] = item
        updatePrice()
        delegate?.didUpdateCart(cartItems)
    }

    func incrementCartItemQuantity(index: Int) {
        updateCartItemQuantity(index: index, quantity: cartItems[index].quantity + 1)
    }

    func decrementCartItemQuantity(index: Int) {
        updateCartItemQuantity(index: index, quantity: max(1, cartItems[index].quantity - 1))
    }

    // MARK: - Price & VAT

    private func updatePrice() {
        var subtotal: Double = 0.0
        for item in cartItems {
            let priceAfterDiscount = item.unitPrice * (1.0 - item.discountRate)
            subtotal += priceAfterDiscount * Double(item.quantity)
        }
        totalAmount = subtotal
        newVatAmount = subtotal * 0.15
        let grandTotal = subtotal + newVatAmount
        delegate?.didUpdateTotals(total: grandTotal, vat: newVatAmount)
    }

    // MARK: - Order Mapping

    private func fillEntity() -> Order {
        return Order(id: nil,
                     payByUserId: payByUserId,
                     customerName: customerName,
                     customerPhone: customerPhone,
                     customerAddress: customerAddress,
                     date: orderDate,
                     totalAmount: totalAmount,
                     orderStatus: orderStatus,
                     paymentMethod: paymentMethod,
                     barcode: barcode,
                     productId: nil,
                     productName: nil,
                     productPerUnitPrice: nil,
                     quantity: 0)
    }

    private func getAllForOrders() -> [Order] {
        var orders: [Order] = []
        for item in cartItems {
            var base = fillEntity()
            base.productId = item.productId
            base.productName = item.name
            base.productPerUnitPrice = item.unitPrice
            base.quantity = item.quantity
            // Line total amount for this item
            let lineTotal = (item.unitPrice * (1.0 - item.discountRate)) * Double(item.quantity)
            base.totalAmount = lineTotal
            orders.append(base)
        }
        return orders
    }

    // MARK: - Persistence & Validation

    func placeOrderToSave() -> Bool {
        // Basic validation
        guard !cartItems.isEmpty else {
            delegate?.showMessage("Cart is empty.")
            return false
        }

        if customerName.isEmpty || customerPhone.isEmpty || customerAddress.isEmpty {
            delegate?.showMessage("Customer details are incomplete.")
            return false
        }

        // Ensure payByUserId is set or mapped from available users
        if payByUserId == nil {
            if let firstUser = users.first {
                payByUserId = firstUser.id
            }
        }

        guard payByUserId != nil else {
            delegate?.showMessage("Please select a payer user.")
            return false
        }

        let ordersToSave = getAllForOrders()
        let success = ordersRepo.saveOrders(ordersToSave)
        if success {
            // Clear cart and refresh totals
            cartItems.removeAll()
            updatePrice()
            delegate?.didPlaceOrderSuccessfully()
            delegate?.showMessage("Order placed successfully.")
        } else {
            delegate?.showMessage("Failed to save order.")
        }
        return success
    }

    // MARK: - UI State & Helpers

    func refreshAll() {
        // Reset filters
        selectedSecondCategory = nil
        selectedThirdCategory = nil
        selectedBrand = nil
        selectedVendor = nil

        searchKey = nil

        // Clear customer/order fields
        customerName = ""
        customerPhone = ""
        customerAddress = ""
        payByUserId = nil
        barcode = ""
        orderDate = Date()
        totalAmount = 0.0
        newVatAmount = 0.0
        orderStatus = "New"
        paymentMethod = ""

        // Reload data
        loadInitialData()
        delegate?.showMessage("Data refreshed.")
    }

    // Expose helper to clear cart from UI if needed
    func clearCart() {
        cartItems.removeAll()
        updatePrice()
        delegate?.didUpdateCart(cartItems)
    }

}