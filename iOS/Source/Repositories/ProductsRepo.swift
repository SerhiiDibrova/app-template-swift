import Foundation

public struct Category {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct Vendor {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public struct Product {
    public var id: String
    public var name: String
    public var price: Double
    public var currencyCode: String
    public var stockQuantity: Int
    public var categoryId: String?
    public var vendorId: String?
    public var metadata: [String: String]

    public init(id: String = "",
                name: String,
                price: Double,
                currencyCode: String,
                stockQuantity: Int,
                categoryId: String? = nil,
                vendorId: String? = nil,
                metadata: [String: String] = [:]) {
        self.id = id
        self.name = name
        self.price = price
        self.currencyCode = currencyCode
        self.stockQuantity = stockQuantity
        self.categoryId = categoryId
        self.vendorId = vendorId
        self.metadata = metadata
    }
}

public struct UIProduct {
    public var id: String
    public var name: String
    public var price: Double
    public var currencyCode: String
    public var stockQuantity: Int
    public var categoryId: String?
    public var vendorId: String?
    public var metadata: [String: String]

    public init(id: String,
                name: String,
                price: Double,
                currencyCode: String,
                stockQuantity: Int,
                categoryId: String? = nil,
                vendorId: String? = nil,
                metadata: [String: String] = [:]) {
        self.id = id
        self.name = name
        self.price = price
        self.currencyCode = currencyCode
        self.stockQuantity = stockQuantity
        self.categoryId = categoryId
        self.vendorId = vendorId
        self.metadata = metadata
    }
}

public struct DataContextSeed {
    public var categories: [Category]
    public var vendors: [Vendor]
    public var products: [Product]

    public init(categories: [Category] = [],
                vendors: [Vendor] = [],
                products: [Product] = []) {
        self.categories = categories
        self.vendors = vendors
        self.products = products
    }
}

final class DataContext {
    private var categories: [String: Category] = [:]
    private var vendors: [String: Vendor] = [:]
    private var products: [String: Product] = [:]
    private let queue = DispatchQueue(label: "com.app.datacontext")

    init(seed: Bool = true, seedData: DataContextSeed? = nil) {
        if seed {
            // Seed from provided data if any, otherwise default seed
            if let s = seedData {
                for c in s.categories { categories[c.id] = c }
                for v in s.vendors { vendors[v.id] = v }
                for p in s.products { products[p.id] = p }
            } else {
                // Default seed
                let cat1 = Category(id: "c1", name: "Electronics")
                let cat2 = Category(id: "c2", name: "Home")
                categories[cat1.id] = cat1
                categories[cat2.id] = cat2

                let v1 = Vendor(id: "v1", name: "Acme Electronics")
                let v2 = Vendor(id: "v2", name: "Global Widgets")
                vendors[v1.id] = v1
                vendors[v2.id] = v2

                let p1 = Product(id: "p1", name: "Smartphone X", price: 799.99, currencyCode: "USD", stockQuantity: 25, categoryId: cat1.id, vendorId: v1.id, metadata: ["color": "Midnight Black"])
                let p2 = Product(id: "p2", name: "Blender 3000", price: 129.99, currencyCode: "USD", stockQuantity: 40, categoryId: cat2.id, vendorId: v2.id, metadata: ["power": "700W"])
                products[p1.id] = p1
                products[p2.id] = p2
            }
        }
    }

    // Read operations
    func allProducts() -> [Product] {
        queue.sync { Array(products.values) }
    }

    func getProduct(by id: String) -> Product? {
        queue.sync { products[id] }
    }

    // Write operations
    func upsertProduct(_ product: Product) -> Product {
        var toStore = product
        if toStore.id.isEmpty {
            toStore.id = UUID().uuidString
        }
        queue.sync {
            products[toStore.id] = toStore
        }
        return toStore
    }

    func removeProduct(by id: String) -> Bool {
        var removed = false
        queue.sync {
            if products.removeValue(forKey: id) != nil { removed = true }
        }
        return removed
    }

    // Inventory
    func adjustInventory(productId: String, delta: Int) -> Bool {
        var success = false
        queue.sync {
            guard var prod = products[productId] else { return }
            let newStock = prod.stockQuantity + delta
            if newStock < 0 { return }
            prod.stockQuantity = newStock
            products[productId] = prod
            success = true
        }
        return success
    }

    func inventoryValue() -> Double {
        queue.sync {
            products.values.reduce(0.0) { acc, p in
                acc + (p.price * Double(p.stockQuantity))
            }
        }
    }

    func totalStock() -> Int {
        queue.sync {
            products.values.reduce(0) { acc, p in
                acc + p.stockQuantity
            }
        }
    }

    // Relationships
    func fetchCategory(by id: String?) -> Category? {
        guard let id = id else { return nil }
        return queue.sync { categories[id] }
    }

    func fetchVendor(by id: String?) -> Vendor? {
        guard let id = id else { return nil }
        return queue.sync { vendors[id] }
    }

    func allCategories() -> [Category] {
        queue.sync { Array(categories.values) }
    }

    func allVendors() -> [Vendor] {
        queue.sync { Array(vendors.values) }
    }
}

// Repository protocol
public protocol RepositoryProtocol {
    func healthCheck() -> Bool
}

// Repositories bundle for wiring
public final class RepositoriesBundle {
    public static let shared = RepositoriesBundle()

    public let productsRepo: ProductsRepo

    private init() {
        // Seeded context ready for bootstrap
        let context = DataContext(seed: true)
        self.productsRepo = ProductsRepo(context: context)
    }
}

// Products repository implementation
public final class ProductsRepo: RepositoryProtocol {
    private let context: DataContext

    public init(context: DataContext? = nil) {
        self.context = context ?? DataContext(seed: true)
    }

    public func healthCheck() -> Bool {
        // Real health check: ensure data context is accessible and seeded
        let hasProducts = !context.allProducts().isEmpty
        let hasCategories = !context.allCategories().isEmpty
        let hasVendors = !context.allVendors().isEmpty
        return hasProducts || (hasCategories && hasVendors)
    }

    // CRUD operations
    public func fetchAllProducts() -> [Product] {
        context.allProducts()
    }

    public func getProductById(_ id: String) -> Product? {
        context.getProduct(by: id)
    }

    @discardableResult
    public func saveProduct(_ product: Product) -> Product {
        context.upsertProduct(product)
    }

    @discardableResult
    public func deleteProduct(_ id: String) -> Bool {
        context.removeProduct(by: id)
    }

    // Inventory management
    @discardableResult
    public func adjustInventory(productId: String, delta: Int) -> Bool {
        context.adjustInventory(productId: productId, delta: delta)
    }

    // Inventory metrics
    public func inventoryValue() -> Double {
        context.inventoryValue()
    }

    public func totalStock() -> Int {
        context.totalStock()
    }

    // Relationship lookups
    public func categoryForProduct(_ product: Product) -> Category? {
        context.fetchCategory(by: product.categoryId)
    }

    public func vendorForProduct(_ product: Product) -> Vendor? {
        context.fetchVendor(by: product.vendorId)
    }

    // UI mapping (FillEntity style)
    public func toUIProduct(_ product: Product) -> UIProduct {
        UIProduct(
            id: product.id,
            name: product.name,
            price: product.price,
            currencyCode: product.currencyCode,
            stockQuantity: product.stockQuantity,
            categoryId: product.categoryId,
            vendorId: product.vendorId,
            metadata: product.metadata
        )
    }

    public func fromUIProduct(_ ui: UIProduct) -> Product {
        Product(
            id: ui.id,
            name: ui.name,
            price: ui.price,
            currencyCode: ui.currencyCode,
            stockQuantity: ui.stockQuantity,
            categoryId: ui.categoryId,
            vendorId: ui.vendorId,
            metadata: ui.metadata
        )
    }

    // Auxiliary data for UI
    public func fetchAllCategories() -> [Category] {
        context.allCategories()
    }

    public func fetchAllVendors() -> [Vendor] {
        context.allVendors()
    }
}