import Foundation

public struct Product: Identifiable, Equatable {
    public var id: String
    public var name: String
    public var price: Double
    public var quantity: Int
    public var createdAt: Date
    public var updatedAt: Date

    public init(id: String = "",
                name: String,
                price: Double,
                quantity: Int,
                createdAt: Date = Date(),
                updatedAt: Date = Date()) {
        self.id = id
        self.name = name
        self.price = price
        self.quantity = quantity
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public protocol ProductsRepoProtocol {
    func fetchAllProducts() -> [Product]
    func fetchProductCount() -> Int
    func createProduct(_ product: Product) -> Product
    func readProduct(by id: String) -> Product?
    func updateProduct(_ product: Product) -> Product?
    func deleteProduct(by id: String) -> Bool
    func bindKPI(_ listener: @escaping () -> Void)
    func bindModule(identifier: String, module: Any)
    func resetSeed()
}

public final class InMemoryProductsRepo: ProductsRepoProtocol {

    private var _products: [Product] = []
    private var kpiListeners: [() -> Void] = []
    private var modules: [String: Any] = [:]
    private let queue = DispatchQueue(label: "InMemoryProductsRepoQueue", attributes: .concurrent)

    public init() {
        self._products = InMemoryProductsRepo.seedData()
    }

    private static func seedData() -> [Product] {
        let base = Date(timeIntervalSince1970: 1672531200) // fixed seed date: 2023-01-01T00:00:00Z
        return [
            Product(id: "seed-1", name: "Widget A", price: 9.99, quantity: 100, createdAt: base, updatedAt: base),
            Product(id: "seed-2", name: "Gadget Pro", price: 19.99, quantity: 50, createdAt: base.addingTimeInterval(60), updatedAt: base.addingTimeInterval(60)),
            Product(id: "seed-3", name: "Doohickey", price: 4.99, quantity: 300, createdAt: base.addingTimeInterval(120), updatedAt: base.addingTimeInterval(120)),
            Product(id: "seed-4", name: "Thingamajig", price: 14.50, quantity: 75, createdAt: base.addingTimeInterval(180), updatedAt: base.addingTimeInterval(180)),
            Product(id: "seed-5", name: "Contraption", price: 99.99, quantity: 10, createdAt: base.addingTimeInterval(240), updatedAt: base.addingTimeInterval(240))
        ]
    }

    public func fetchAllProducts() -> [Product] {
        return queue.sync { _products }
    }

    public func fetchProductCount() -> Int {
        return queue.sync { _products.count }
    }

    public func createProduct(_ product: Product) -> Product {
        var createdProduct: Product!
        let now = Date()
        queue.sync(flags: .barrier) {
            var newProduct = product
            newProduct.id = UUID().uuidString
            newProduct.createdAt = now
            newProduct.updatedAt = now
            _products.append(newProduct)
            createdProduct = newProduct
        }
        notifyKPIBindingsOutside()
        return createdProduct
    }

    public func readProduct(by id: String) -> Product? {
        return queue.sync { _products.first(where: { $0.id == id }) }
    }

    public func updateProduct(_ product: Product) -> Product? {
        var updatedProduct: Product?
        queue.sync(flags: .barrier) {
            if let index = _products.firstIndex(where: { $0.id == product.id }) {
                var p = product
                p.updatedAt = Date()
                _products[index] = p
                updatedProduct = p
            }
        }
        if updatedProduct != nil {
            notifyKPIBindingsOutside()
        }
        return updatedProduct
    }

    public func deleteProduct(by id: String) -> Bool {
        var success = false
        queue.sync(flags: .barrier) {
            if let index = _products.firstIndex(where: { $0.id == id }) {
                _products.remove(at: index)
                success = true
            }
        }
        if success {
            notifyKPIBindingsOutside()
        }
        return success
    }

    public func bindKPI(_ listener: @escaping () -> Void) {
        queue.async(flags: .barrier) {
            self.kpiListeners.append(listener)
        }
    }

    private func notifyKPIBindingsOutside() {
        let listeners = queue.sync { kpiListeners }
        for listener in listeners {
            listener()
        }
    }

    public func bindModule(identifier: String, module: Any) {
        queue.async(flags: .barrier) {
            self.modules[identifier] = module
        }
    }

    public func resetSeed() {
        queue.sync(flags: .barrier) {
            self._products = InMemoryProductsRepo.seedData()
        }
        notifyKPIBindingsOutside()
    }
}