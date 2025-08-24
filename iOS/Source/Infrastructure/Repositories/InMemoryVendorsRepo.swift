import Foundation

public struct Vendor: Equatable {
    public var id: String
    public var name: String
    public var category: String
    public var location: String
    public var rating: Double
    public var isActive: Bool
    public var description: String?

    public init(id: String, name: String, category: String, location: String, rating: Double, isActive: Bool, description: String? = nil) {
        self.id = id
        self.name = name
        self.category = category
        self.location = location
        self.rating = rating
        self.isActive = isActive
        self.description = description
    }
}

public protocol VendorsRepoProtocol {
    func fetchAllVendors() -> [Vendor]
    func fetchVendor(byId id: String) -> Vendor?
    func addVendor(_ vendor: Vendor) -> Vendor
    func updateVendor(_ vendor: Vendor) -> Vendor?
    func deleteVendor(byId id: String) -> Bool
}

public final class InMemoryVendorsRepo: VendorsRepoProtocol {
    private var vendors: [Vendor] = []
    private let queue = DispatchQueue(label: "com.example.InMemoryVendorsRepo")

    public init() {
        seedData()
    }

    private func seedData() {
        let v1 = Vendor(
            id: "vendor-1",
            name: "Acme Supplies",
            category: "Industrial",
            location: "New York, NY",
            rating: 4.6,
            isActive: true,
            description: "Provider of industrial equipment and supplies."
        )
        let v2 = Vendor(
            id: "vendor-2",
            name: "BrightTech Electronics",
            category: "Electronics",
            location: "San Francisco, CA",
            rating: 4.8,
            isActive: true,
            description: "High-quality consumer and professional electronics."
        )
        let v3 = Vendor(
            id: "vendor-3",
            name: "GreenLeaf Agritech",
            category: "Agriculture",
            location: "Davis, CA",
            rating: 4.5,
            isActive: true,
            description: "Agricultural solutions and equipment."
        )
        let v4 = Vendor(
            id: "vendor-4",
            name: "Nimbus Cloud Services",
            category: "IT Services",
            location: "Austin, TX",
            rating: 4.7,
            isActive: true,
            description: "Cloud hosting and managed IT services."
        )
        let v5 = Vendor(
            id: "vendor-5",
            name: "Marlin Manufacturing",
            category: "Industrial",
            location: "Chicago, IL",
            rating: 4.4,
            isActive: false,
            description: "Machinery and tooling manufacturer."
        )
        vendors = [v1, v2, v3, v4, v5]
    }

    public func fetchAllVendors() -> [Vendor] {
        return queue.sync { vendors }
    }

    public func fetchVendor(byId id: String) -> Vendor? {
        return queue.sync { vendors.first { $0.id == id } }
    }

    public func addVendor(_ vendor: Vendor) -> Vendor {
        var newVendor = vendor
        queue.sync {
            if newVendor.id.isEmpty {
                newVendor.id = "vendor-\(self.vendors.count + 1)"
            }
            self.vendors.append(newVendor)
        }
        return newVendor
    }

    public func updateVendor(_ vendor: Vendor) -> Vendor? {
        var updatedVendor: Vendor?
        queue.sync {
            if let index = self.vendors.firstIndex(where: { $0.id == vendor.id }) {
                self.vendors[index] = vendor
                updatedVendor = vendor
            }
        }
        return updatedVendor
    }

    public func deleteVendor(byId id: String) -> Bool {
        var didDelete = false
        queue.sync {
            if let index = self.vendors.firstIndex(where: { $0.id == id }) {
                self.vendors.remove(at: index)
                didDelete = true
            }
        }
        return didDelete
    }

    public func resetSeed() {
        queue.sync {
            seedData()
        }
    }
}