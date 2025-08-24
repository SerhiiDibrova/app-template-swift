import Foundation

public struct FinalPojectProduct {
    public let productId: String
    public let name: String
    public let secondCategory: String
    public let thirdCategory: String
    public let brand: String
    public let vendor: String
    public let price: Double
}

public struct FinalPojectOrderLine {
    public let productId: String
    public let quantity: Int
    public let unitPrice: Double
    public var lineTotal: Double { Double(quantity) * unitPrice }
}

public struct FinalPojectOrder {
    public let orderId: String
    public let customerName: String
    public let items: [FinalPojectOrderLine]
    public var total: Double { items.reduce(0) { $0 + $1.lineTotal } }
}

public protocol FinalPojectOrdersRepo {
    func saveOrders(_ orders: [FinalPojectOrder]) -> Bool
    func getAll(searchKey: String?) -> [FinalPojectProduct]
    func loadInitialLookupData() -> (secondCategories: [String], thirdCategories: [String], brands: [String], vendors: [String], users: [String])
}

public final class InMemoryFinalPojectOrdersRepo: FinalPojectOrdersRepo {
    private var products: [FinalPojectProduct] = []
    private var orders: [FinalPojectOrder] = []
    private var secondCategories: [String] = []
    private var thirdCategories: [String] = []
    private var brands: [String] = []
    private var vendors: [String] = []
    private var users: [String] = []
    
    public init() {
        self.secondCategories = ["Electronics", "Home", "Garden"]
        self.thirdCategories = ["Mobile", "TV", "Kitchen", "Tools"]
        self.brands = ["Acme", "Globex", "Initech"]
        self.vendors = ["VendorA", "VendorB"]
        self.users = ["alice", "bob", "carol"]
        self.products = [
            FinalPojectProduct(productId: "P001", name: "Smartphone", secondCategory: "Electronics", thirdCategory: "Mobile", brand: "Globex", vendor: "VendorA", price: 299.99),
            FinalPojectProduct(productId: "P002", name: "Smart TV", secondCategory: "Electronics", thirdCategory: "TV", brand: "Acme", vendor: "VendorB", price: 499.99),
            FinalPojectProduct(productId: "P003", name: "Coffee Maker", secondCategory: "Home", thirdCategory: "Kitchen", brand: "Initech", vendor: "VendorA", price: 89.99)
        ]
    }
    
    public func saveOrders(_ orders: [FinalPojectOrder]) -> Bool {
        self.orders.append(contentsOf: orders)
        return true
    }
    
    public func getAll(searchKey: String?) -> [FinalPojectProduct] {
        if let key = searchKey, !key.isEmpty {
            let lower = key.lowercased()
            return products.filter { p in
                p.productId.lowercased().contains(lower) ||
                p.name.lowercased().contains(lower) ||
                p.secondCategory.lowercased().contains(lower) ||
                p.thirdCategory.lowercased().contains(lower) ||
                p.brand.lowercased().contains(lower) ||
                p.vendor.lowercased().contains(lower)
            }
        } else {
            return products
        }
    }
    
    public func loadInitialLookupData() -> (secondCategories: [String], thirdCategories: [String], brands: [String], vendors: [String], users: [String]) {
        return (secondCategories, thirdCategories, brands, vendors, users)
    }
}