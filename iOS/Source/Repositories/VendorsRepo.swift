import Foundation

public struct Vendor: Codable, Identifiable {
    public let id: String
    public var name: String
    public var code: String?

    public init(id: String, name: String, code: String? = nil) {
        self.id = id
        self.name = name
        self.code = code
    }
}

public final class VendorsRepo: RepositoryProtocol {
    private var storage: [String: Vendor] = [:]
    private let queue = DispatchQueue(label: "com.bootstrap.VendorsRepo", attributes: .concurrent)
    private let context: Any?

    public var masterCategoriesRepo: AnyObject?
    public var productsRepo: AnyObject?

    public init(context: Any? = nil) {
        self.context = context
        seedDefaultVendors()
    }

    public func healthCheck() -> Bool {
        var healthy = false
        queue.sync {
            healthy = !(self.storage.isEmpty && self.context == nil)
        }
        return healthy
    }

    public func fetchAllVendors() -> [Vendor] {
        var vendors: [Vendor] = []
        queue.sync {
            vendors = Array(self.storage.values)
        }
        return vendors.sorted { $0.id < $1.id }
    }

    public func getVendorById(_ id: String) -> Vendor? {
        var vendor: Vendor?
        queue.sync {
            vendor = self.storage[id]
        }
        return vendor
    }

    @discardableResult
    public func saveVendor(_ vendor: Vendor) -> Vendor {
        queue.sync(flags: .barrier) {
            self.storage[vendor.id] = vendor
        }
        return vendor
    }

    @discardableResult
    public func deleteVendor(_ id: String) -> Bool {
        var removed = false
        queue.sync(flags: .barrier) {
            removed = self.storage.removeValue(forKey: id) != nil
        }
        return removed
    }

    public func searchVendors(byName nameQuery: String) -> [Vendor] {
        var result: [Vendor] = []
        queue.sync {
            result = self.storage.values.filter { $0.name.range(of: nameQuery, options: .caseInsensitive) != nil }
        }
        return result.sorted { $0.id < $1.id }
    }

    public func lookupVendors(forIds ids: [String]) -> [Vendor] {
        var list: [Vendor] = []
        queue.sync {
            for id in ids {
                if let v = self.storage[id] {
                    list.append(v)
                }
            }
        }
        return list.sorted { $0.id < $1.id }
    }

    private func seedDefaultVendors() {
        let initial: [Vendor] = [
            Vendor(id: "VND-1001", name: "Acme Components", code: "ACM"),
            Vendor(id: "VND-1002", name: "Globex Corporation", code: "GLX"),
            Vendor(id: "VND-1003", name: "Initech Supplies", code: "INT")
        ]
        queue.sync(flags: .barrier) {
            for v in initial {
                self.storage[v.id] = v
            }
        }
    }
}