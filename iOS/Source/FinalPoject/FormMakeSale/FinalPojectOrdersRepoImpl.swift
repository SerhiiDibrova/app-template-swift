import Foundation

public final class FinalPojectOrdersRepoImpl: FinalPojectOrdersRepo {
    private var products: [FinalPojectProduct] = []
    private var orders: [FinalPojectOrder] = []

    private var secondCategories: [SecondCategory] = []
    private var thirdCategories: [ThirdCategory] = []
    private var brands: [Brand] = []
    private var vendors: [Vendor] = []
    private var users: [User] = []

    public init() {
        seedData()
    }

    public func getAll(searchKey: String?) -> [FinalPojectProduct] {
        guard let key = searchKey?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else {
            return products
        }
        let lowerKey = key.lowercased()
        return products.filter { product in
            if product.id.lowercased().contains(lowerKey) {
                return true
            }
            if product.name.lowercased().contains(lowerKey) {
                return true
            }
            if let tags = product.tags, tags.contains(where: { $0.lowercased().contains(lowerKey) }) {
                return true
            }
            return false
        }
    }

    public func loadInitialLookupData() -> (secondCategories: [SecondCategory], thirdCategories: [ThirdCategory], brands: [Brand], vendors: [Vendor], users: [User]) {
        return (secondCategories, thirdCategories, brands, vendors, users)
    }

    public func saveOrders(_ orders: [FinalPojectOrder]) -> Bool {
        guard !orders.isEmpty else { return false }
        self.orders.append(contentsOf: orders)
        return true
    }

    private func seedData() {
        // Seed categories
        self.secondCategories = [
            SecondCategory(id: "SC1", name: "Electronics"),
            SecondCategory(id: "SC2", name: "Home"),
            SecondCategory(id: "SC3", name: "Accessories")
        ]

        self.thirdCategories = [
            ThirdCategory(id: "TC1", name: "Laptops"),
            ThirdCategory(id: "TC2", name: "Smartphones"),
            ThirdCategory(id: "TC3", name: "Home Appliances")
        ]

        // Seed brands
        self.brands = [
            Brand(id: "B1", name: "Apple"),
            Brand(id: "B2", name: "Samsung"),
            Brand(id: "B3", name: "Sony")
        ]

        // Seed vendors
        self.vendors = [
            Vendor(id: "V1", name: "TechVendorOne"),
            Vendor(id: "V2", name: "TechVendorTwo")
        ]

        // Seed users
        self.users = [
            User(id: "U1", name: "Admin User", email: "admin@example.com"),
            User(id: "U2", name: "Guest User", email: "guest@example.com")
        ]

        // Seed products
        self.products = [
            FinalPojectProduct(
                id: "P001",
                name: "MacBook Pro 14\"",
                price: 1999.99,
                tags: ["laptop", "apple", "mac"],
                categoryId: "TC1",
                brandId: "B1",
                vendorId: "V1"
            ),
            FinalPojectProduct(
                id: "P002",
                name: "iPhone 13",
                price: 799.99,
                tags: ["phone", "apple"],
                categoryId: "TC2",
                brandId: "B1",
                vendorId: "V2"
            ),
            FinalPojectProduct(
                id: "P003",
                name: "Samsung Galaxy S21",
                price: 699.99,
                tags: ["phone", "android"],
                categoryId: "TC2",
                brandId: "B2",
                vendorId: "V2"
            ),
            FinalPojectProduct(
                id: "P004",
                name: "Bravia 65\" TV",
                price: 999.99,
                tags: ["tv", "electronics"],
                categoryId: "TC3",
                brandId: "B3",
                vendorId: "V1"
            )
        ]
    }
}