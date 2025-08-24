import Foundation

public struct Vendor {
    public var id: String
    public var name: String
    public var contactInfo: String?
    public var address: String?
    public var note: String?
    
    public init(id: String = "", name: String, contactInfo: String? = nil, address: String? = nil, note: String? = nil) {
        self.id = id
        self.name = name
        self.contactInfo = contactInfo
        self.address = address
        self.note = note
    }
}

public struct Product {
    public var id: String
    public var name: String
    public var vendorId: String?
    
    public init(id: String = "", name: String, vendorId: String? = nil) {
        self.id = id
        self.name = name
        self.vendorId = vendorId
    }
}

public struct VendorKPI {
    public var perVendorProductCounts: [String: Int]
    
    public init(perVendorProductCounts: [String: Int]) {
        self.perVendorProductCounts = perVendorProductCounts
    }
}

public protocol VendorsRepo {
    // Vendor CRUD
    func createVendor(_ vendor: Vendor) -> Vendor
    func getVendor(byId id: String) -> Vendor?
    func updateVendor(_ vendor: Vendor) -> Vendor?
    func deleteVendor(byId id: String) -> Bool
    func getAllVendors() -> [Vendor]
    
    // UI lookups
    func getVendorOptions() -> [(id: String, name: String)]
    
    // Product management (for consistency)
    func createProduct(_ product: Product) -> Product
    func getProducts(byVendorId vendorId: String) -> [Product]
    func deleteProduct(byId id: String) -> Bool
    
    // KPI
    func vendorKPIs() -> VendorKPI
}

public final class VendorsRepoImpl: VendorsRepo {
    private var vendors: [Vendor] = []
    private var products: [Product] = []
    
    public init() {
        seedDataIfNeeded()
    }
    
    // MARK: - CRUD for Vendors
    
    public func createVendor(_ vendor: Vendor) -> Vendor {
        var newVendor = vendor
        if newVendor.id.isEmpty || vendors.contains(where: { $0.id == newVendor.id }) {
            newVendor.id = UUID().uuidString
        }
        while vendors.contains(where: { $0.id == newVendor.id }) {
            newVendor.id = UUID().uuidString
        }
        vendors.append(newVendor)
        return newVendor
    }
    
    public func getVendor(byId id: String) -> Vendor? {
        return vendors.first(where: { $0.id == id })
    }
    
    public func updateVendor(_ vendor: Vendor) -> Vendor? {
        if let index = vendors.firstIndex(where: { $0.id == vendor.id }) {
            vendors[index] = vendor
            return vendor
        }
        return nil
    }
    
    public func deleteVendor(byId id: String) -> Bool {
        guard let index = vendors.firstIndex(where: { $0.id == id }) else { return false }
        vendors.remove(at: index)
        // Maintain data consistency with products: remove products linked to this vendor
        products.removeAll { $0.vendorId == id }
        return true
    }
    
    public func getAllVendors() -> [Vendor] {
        return vendors
    }
    
    // MARK: - UI Lookup / Dropdown
    
    public func getVendorOptions() -> [(id: String, name: String)] {
        return vendors.map { (id: $0.id, name: $0.name) }
    }
    
    // MARK: - Product management (for consistency)
    
    public func createProduct(_ product: Product) -> Product {
        var newProduct = product
        if newProduct.id.isEmpty {
            newProduct.id = UUID().uuidString
        }
        // If vendor link exists, ensure the vendor exists (best effort)
        if let vendorId = newProduct.vendorId {
            if !vendors.contains(where: { $0.id == vendorId }) {
                newProduct.vendorId = nil
            }
        }
        // Ensure unique ID
        while products.contains(where: { $0.id == newProduct.id }) {
            newProduct.id = UUID().uuidString
        }
        products.append(newProduct)
        return newProduct
    }
    
    public func getProducts(byVendorId vendorId: String) -> [Product] {
        return products.filter { $0.vendorId == vendorId }
    }
    
    public func deleteProduct(byId id: String) -> Bool {
        guard let index = products.firstIndex(where: { $0.id == id }) else { return false }
        products.remove(at: index)
        return true
    }
    
    // MARK: - KPI Metrics
    
    public func vendorKPIs() -> VendorKPI {
        var counts: [String: Int] = [:]
        for v in vendors {
            let count = products.filter { $0.vendorId == v.id }.count
            counts[v.id] = count
        }
        return VendorKPI(perVendorProductCounts: counts)
    }
    
    // MARK: - Seed / Helpers
    
    private func seedDataIfNeeded() {
        if !vendors.isEmpty { return }
        // Seed some sample vendors
        let v1 = Vendor(name: "Acme Supplies", contactInfo: "contact@acme.example", address: "123 Market St")
        let v2 = Vendor(name: "Global Widgets", contactInfo: "support@globalwidgets.io", address: "88 Innovation Ave")
        let s1 = createVendor(v1)
        let s2 = createVendor(v2)
        
        // Seed some products linked to vendors
        let p1 = Product(name: "Widget A", vendorId: s1.id)
        let p2 = Product(name: "Widget B", vendorId: s1.id)
        let p3 = Product(name: "Gadget", vendorId: s2.id)
        _ = createProduct(p1)
        _ = createProduct(p2)
        _ = createProduct(p3)
    }
}