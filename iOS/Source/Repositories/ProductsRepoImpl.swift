import Foundation

struct Category {
    let id: String
    let name: String
}

struct Vendor {
    let id: String
    let name: String
}

struct Product {
    var id: String
    var name: String
    var categoryId: String?
    var vendorId: String?
    var price: Double
    var quantity: Int
    var createdAt: Date
    var updatedAt: Date
}

protocol MasterCategoriesRepo {
    func getCategory(by id: String) -> Category?
    func allCategories() -> [Category]
}

protocol VendorsRepo {
    func getVendor(by id: String) -> Vendor?
    func allVendors() -> [Vendor]
}

protocol ProductsRepo {
    func createProduct(_ p: Product) -> Product
    func readProduct(by id: String) -> Product?
    func updateProduct(_ p: Product) -> Product?
    func deleteProduct(by id: String) -> Bool
    func allProducts() -> [Product]
    func inventoryValue() -> Double
    func totalStockCount() -> Int
    func categoryLookup(for id: String) -> String?
    func vendorLookup(for id: String) -> String?
    func adjustInventoryForSale(productId: String, soldQty: Int) -> Bool
    func recalculateValueForProduct(_ id: String) -> Double?
}

extension Notification.Name {
    static let productsUpdated = Notification.Name("ProductsUpdated")
    static let productCreated = Notification.Name("ProductCreated")
    static let productUpdated = Notification.Name("ProductUpdated")
    static let productDeleted = Notification.Name("ProductDeleted")
}

class ProductsRepoImpl: ProductsRepo {
    private var products: [String: Product] = [:]
    private let categoriesRepo: MasterCategoriesRepo
    private let vendorsRepo: VendorsRepo

    init(categoriesRepo: MasterCategoriesRepo, vendorsRepo: VendorsRepo, seed: Bool = false) {
        self.categoriesRepo = categoriesRepo
        self.vendorsRepo = vendorsRepo
        if seed {
            seedInitialData()
        }
    }

    func createProduct(_ p: Product) -> Product {
        var newProduct = p
        let now = Date()
        newProduct.createdAt = now
        newProduct.updatedAt = now
        products[newProduct.id] = newProduct
        NotificationCenter.default.post(name: .productCreated, object: newProduct)
        NotificationCenter.default.post(name: .productsUpdated, object: nil)
        return newProduct
    }

    func readProduct(by id: String) -> Product? {
        return products[id]
    }

    func updateProduct(_ p: Product) -> Product? {
        guard products[p.id] != nil else { return nil }
        var updated = p
        updated.updatedAt = Date()
        products[updated.id] = updated
        NotificationCenter.default.post(name: .productUpdated, object: updated)
        NotificationCenter.default.post(name: .productsUpdated, object: nil)
        return updated
    }

    func deleteProduct(by id: String) -> Bool {
        if let removed = products.removeValue(forKey: id) {
            NotificationCenter.default.post(name: .productDeleted, object: removed)
            NotificationCenter.default.post(name: .productsUpdated, object: nil)
            return true
        } else {
            return false
        }
    }

    func allProducts() -> [Product] {
        return Array(products.values)
    }

    func inventoryValue() -> Double {
        return products.values.reduce(0.0) { acc, p in
            acc + (p.price * Double(p.quantity))
        }
    }

    func totalStockCount() -> Int {
        return products.values.reduce(0) { acc, p in
            acc + p.quantity
        }
    }

    func categoryLookup(for id: String) -> String? {
        return categoriesRepo.getCategory(by: id)?.name
    }

    func vendorLookup(for id: String) -> String? {
        return vendorsRepo.getVendor(by: id)?.name
    }

    func adjustInventoryForSale(productId: String, soldQty: Int) -> Bool {
        guard soldQty > 0, var p = products[productId], p.quantity >= soldQty else {
            return false
        }
        p.quantity -= soldQty
        p.updatedAt = Date()
        products[productId] = p
        NotificationCenter.default.post(name: .productUpdated, object: p)
        NotificationCenter.default.post(name: .productsUpdated, object: nil)
        return true
    }

    func recalculateValueForProduct(_ id: String) -> Double? {
        guard let p = products[id] else { return nil }
        return p.price * Double(p.quantity)
    }

    private func seedInitialData() {
        let now = Date()
        let sample1 = Product(id: "p1", name: "Sample Product A", categoryId: nil, vendorId: nil, price: 9.99, quantity: 100, createdAt: now, updatedAt: now)
        let sample2 = Product(id: "p2", name: "Sample Product B", categoryId: nil, vendorId: nil, price: 19.99, quantity: 50, createdAt: now, updatedAt: now)
        _ = createProduct(sample1)
        _ = createProduct(sample2)
    }
}