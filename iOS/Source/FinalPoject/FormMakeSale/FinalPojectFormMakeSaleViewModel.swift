package FinalPojectFormMakeSaleViewModel

import Foundation

struct Second {
    let id: String
    let name: String
}

struct Third {
    let id: String
    let name: String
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

struct Product {
    let id: String
    let name: String
    let price: Double
    let vatRate: Double
    let secondId: String?
    let thirdId: String?
    let brandId: String?
    let vendorId: String?
    let stock: Int
    let description: String?
}

struct CartItem {
    let product: Product
    var quantity: Int
    var lineTotal: Double {
        return Double(quantity) * product.price
    }
}

struct OrderDetail {
    let productId: String
    let quantity: Int
    let unitPrice: Double
    var lineTotal: Double {
        return Double(quantity) * unitPrice
    }
}

struct Order {
    let id: String
    let customerId: String?
    let date: Date
    let items: [OrderDetail]
    let subtotal: Double
    let vat: Double
    let total: Double
}

struct Totals {
    var subtotal: Double
    var vat: Double
    var grandTotal: Double
}

struct LookupData {
    let products: [Product]
    let secondOptions: [Second]
    let thirdOptions: [Third]
    let brands: [Brand]
    let vendors: [Vendor]
    let users: [User]
}

protocol FinalPojectOrdersRepo {
    func loadInitialLookupData(completion: @escaping (LookupData) -> Void)
    func saveOrders(_ orders: [Order], completion: @escaping (Result<Void, Error>) -> Void)
}

protocol FinalPojectFormMakeSaleViewModelDelegate: AnyObject {
    func didUpdateProducts(_ products: [Product])
    func didUpdateCart(_ cart: [CartItem])
    func didUpdateSelectedProduct(_ product: Product?)
    func didUpdateTotals(_ totals: Totals)
    func didUpdateLookupOptions(secondOptions: [Second], thirdOptions: [Third], brands: [Brand], vendors: [Vendor], users: [User])
    func showError(_ message: String)
    func didPlaceOrderSuccess()
    func didPlaceOrderFailure(_ error: String)
}

final class FinalPojectFormMakeSaleViewModel {
    weak var delegate: FinalPojectFormMakeSaleViewModelDelegate?

    private let repo: FinalPojectOrdersRepo

    private(set) var allProducts: [Product] = []
    private(set) var filteredProducts: [Product] = []
    private(set) var cart: [CartItem] = []
    private(set) var selectedProduct: Product?
    private(set) var currentCustomerId: String?
    private(set) var totals: Totals = Totals(subtotal: 0, vat: 0, grandTotal: 0)

    private var currentQuery: String = ""
    private var currentSecondId: String?
    private var currentThirdId: String?
    private var currentBrandId: String?
    private var currentVendorId: String?

    // Lookup data caches for validation
    private(set) var secondOptions: [Second] = []
    private(set) var thirdOptions: [Third] = []
    private(set) var brands: [Brand] = []
    private(set) var vendors: [Vendor] = []
    private(set) var users: [User] = []

    init(repo: FinalPojectOrdersRepo) {
        self.repo = repo
        loadInitialData()
    }

    func loadInitialData() {
        repo.loadInitialLookupData { [weak self] data in
            guard let self = self else { return }
            self.allProducts = data.products
            self.filteredProducts = data.products
            self.secondOptions = data.secondOptions
            self.thirdOptions = data.thirdOptions
            self.brands = data.brands
            self.vendors = data.vendors
            self.users = data.users
            self.delegate?.didUpdateProducts(self.filteredProducts)
            self.delegate?.didUpdateLookupOptions(secondOptions: self.secondOptions,
                                                  thirdOptions: self.thirdOptions,
                                                  brands: self.brands,
                                                  vendors: self.vendors,
                                                  users: self.users)
            self.updateTotals()
        }
    }

    // Filtering
    func filterBySearch(_ query: String) {
        currentQuery = query
        applyFilters()
    }

    func filterBySecond(_ secondId: String?) {
        currentSecondId = secondId
        applyFilters()
    }

    func filterByThird(_ thirdId: String?) {
        currentThirdId = thirdId
        applyFilters()
    }

    func filterByBrand(_ brandId: String?) {
        currentBrandId = brandId
        applyFilters()
    }

    func filterByVendor(_ vendorId: String?) {
        currentVendorId = vendorId
        applyFilters()
    }

    func refreshProductList() {
        currentQuery = ""
        currentSecondId = nil
        currentThirdId = nil
        currentBrandId = nil
        currentVendorId = nil
        filteredProducts = allProducts
        delegate?.didUpdateProducts(filteredProducts)
    }

    func clearSearchAndShowAll() {
        refreshProductList()
    }

    private func applyFilters() {
        var results = allProducts

        if !currentQuery.isEmpty {
            let q = currentQuery.lowercased()
            results = results.filter { product in
                let inName = product.name.lowercased().contains(q)
                let inDesc = (product.description ?? "").lowercased().contains(q)
                return inName || inDesc
            }
        }

        if let sid = currentSecondId {
            results = results.filter { $0.secondId == sid }
        }
        if let tid = currentThirdId {
            results = results.filter { $0.thirdId == tid }
        }
        if let bid = currentBrandId {
            results = results.filter { $0.brandId == bid }
        }
        if let vid = currentVendorId {
            results = results.filter { $0.vendorId == vid }
        }

        filteredProducts = results
        delegate?.didUpdateProducts(filteredProducts)
    }

    // Product selection
    func selectProduct(_ productId: String) {
        selectedProduct = allProducts.first(where: { $0.id == productId })
        delegate?.didUpdateSelectedProduct(selectedProduct)
    }

    // Cart management
    func addSelectedProductToCart(quantity: Int) {
        guard let product = selectedProduct else { return }
        if quantity <= 0 { return }

        // Stock validation
        let existingQtyInCart = cart.first(where: { $0.product.id == product.id })?.quantity ?? 0
        if existingQtyInCart + quantity > product.stock {
            delegate?.showError("Requested quantity exceeds available stock.")
            return
        }

        if let index = cart.firstIndex(where: { $0.product.id == product.id }) {
            cart[index].quantity += quantity
        } else {
            cart.append(CartItem(product: product, quantity: quantity))
        }
        delegate?.didUpdateCart(cart)
        updateTotals()
    }

    func removeSelectedCartItem(at index: Int) {
        guard index >= 0 && index < cart.count else { return }
        cart.remove(at: index)
        delegate?.didUpdateCart(cart)
        updateTotals()
    }

    func updatePrices() {
        updateTotals()
        delegate?.didUpdateTotals(totals)
    }

    private func updateTotals() {
        let subtotal = cart.reduce(0.0) { $0 + Double($1.quantity) * $1.product.price }
        let vat = cart.reduce(0.0) { $0 + Double($1.quantity) * $1.product.price * $1.product.vatRate }
        let grand = subtotal + vat
        totals = Totals(subtotal: subtotal, vat: vat, grandTotal: grand)
        delegate?.didUpdateTotals(totals)
    }

    // Order assembly
    func fillEntity() -> Order? {
        guard !cart.isEmpty else { return nil }
        let orderItems = cart.map { ci in
            OrderDetail(productId: ci.product.id, quantity: ci.quantity, unitPrice: ci.product.price)
        }
        let id = UUID().uuidString
        let customerId = currentCustomerId
        let date = Date()
        let subtotal = totals.subtotal
        let vat = totals.vat
        let total = totals.grandTotal
        return Order(id: id, customerId: customerId, date: date, items: orderItems, subtotal: subtotal, vat: vat, total: total)
    }

    func getAllForOrders() -> [Order] {
        if let order = fillEntity() {
            return [order]
        }
        return []
    }

    // Save
    func attemptPlaceOrder() {
        // Validate customer
        guard let customerId = currentCustomerId, !cart.isEmpty else {
            delegate?.showError("Please select customer and add at least one item to the cart.")
            return
        }

        // Validate customer exists in loaded lookup data
        guard users.contains(where: { $0.id == customerId }) else {
            delegate?.showError("Selected customer is not valid.")
            return
        }

        // Validate order can be built
        guard let order = fillEntity() else {
            delegate?.showError("Unable to create order.")
            return
        }

        repo.saveOrders([order]) { [weak self] result in
            switch result {
            case .success:
                self?.delegate?.didPlaceOrderSuccess()
                self?.resetState()
            case .failure(let error):
                self?.delegate?.didPlaceOrderFailure(error.localizedDescription)
            }
        }
    }

    private func resetState() {
        cart.removeAll()
        selectedProduct = nil
        totals = Totals(subtotal: 0, vat: 0, grandTotal: 0)
        delegate?.didUpdateCart(cart)
        delegate?.didUpdateSelectedProduct(nil)
        delegate?.didUpdateTotals(totals)
    }

    func setCustomer(_ customerId: String) {
        currentCustomerId = customerId
    }
}

final class InMemoryFinalPojectOrdersRepo: FinalPojectOrdersRepo {
    func loadInitialLookupData(completion: @escaping (LookupData) -> Void) {
        let secondOptions = [
            Second(id: "sec1", name: "Electronics"),
            Second(id: "sec2", name: "Home")
        ]
        let thirdOptions = [
            Third(id: "th1", name: "Modern"),
            Third(id: "th2", name: "Classic")
        ]
        let brands = [
            Brand(id: "b1", name: "BrandA"),
            Brand(id: "b2", name: "BrandB")
        ]
        let vendors = [
            Vendor(id: "v1", name: "VendorX"),
            Vendor(id: "v2", name: "VendorY")
        ]
        let users = [
            User(id: "u1", name: "Alice"),
            User(id: "u2", name: "Bob")
        ]
        let products = [
            Product(id: "p1", name: "Smartphone", price: 299.99, vatRate: 0.2, secondId: "sec1", thirdId: "th1", brandId: "b1", vendorId: "v1", stock: 10, description: "Phone"),
            Product(id: "p2", name: "Vacuum", price: 199.99, vatRate: 0.2, secondId: "sec2", thirdId: "th2", brandId: "b2", vendorId: "v2", stock: 5, description: "Vacuum cleaner"),
            Product(id: "p3", name: "Laptop", price: 999.99, vatRate: 0.2, secondId: "sec1", thirdId: "th1", brandId: "b1", vendorId: "v1", stock: 3, description: "Laptop computer")
        ]
        completion(LookupData(products: products, secondOptions: secondOptions, thirdOptions: thirdOptions, brands: brands, vendors: vendors, users: users))
    }

    func saveOrders(_ orders: [Order], completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.5) {
            completion(.success(()))
        }
    }
}