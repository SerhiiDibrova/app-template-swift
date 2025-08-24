package VendorsRepoProtocol
import Foundation
import Combine

// MARK: - Mapper Protocols
protocol FillEntityMapper {
    associatedtype Domain
    associatedtype UI
    func toUI(_ domain: Domain) -> UI
    func toDomain(_ ui: UI) -> Domain
}

// MARK: - Domain/UI Models
struct VendorDomain: Codable {
    let id: UUID
    var name: String
    var phone: String?
    var email: String?
}

struct VendorUI {
    let id: UUID
    var displayName: String
    var contact: String?
}

// MARK: - Concrete Mapper
struct VendorMapper: FillEntityMapper {
    typealias Domain = VendorDomain
    typealias UI = VendorUI

    func toUI(_ domain: VendorDomain) -> VendorUI {
        VendorUI(id: domain.id, displayName: domain.name, contact: domain.phone)
    }

    func toDomain(_ ui: VendorUI) -> VendorDomain {
        VendorDomain(id: ui.id, name: ui.displayName, phone: ui.contact, email: nil)
    }
}

// MARK: - Storage Protocol & Implementations
protocol VendorStorageProtocol {
    func fetchAll() -> [VendorDomain]
    func get(byId id: UUID) -> VendorDomain?
    func create(_ vendor: VendorDomain) -> VendorDomain
    func update(_ vendor: VendorDomain) -> VendorDomain?
    func delete(byId id: UUID) -> Bool
    var count: Int { get }
}

// In-memory storage (storage-agnostic backing)
final class InMemoryVendorStorage: VendorStorageProtocol {
    private var vendors: [UUID: VendorDomain] = [:]
    private let queue = DispatchQueue(label: "InMemoryVendorStorageQueue")

    init(seed: [VendorDomain] = []) {
        for v in seed {
            vendors[v.id] = v
        }
    }

    var count: Int {
        queue.sync { vendors.count }
    }

    func fetchAll() -> [VendorDomain] {
        queue.sync { Array(vendors.values) }
    }

    func get(byId id: UUID) -> VendorDomain? {
        queue.sync { vendors[id] }
    }

    func create(_ vendor: VendorDomain) -> VendorDomain {
        queue.sync {
            vendors[vendor.id] = vendor
            return vendor
        }
    }

    func update(_ vendor: VendorDomain) -> VendorDomain? {
        queue.sync {
            guard vendors[vendor.id] != nil else { return nil }
            vendors[vendor.id] = vendor
            return vendor
        }
    }

    func delete(byId id: UUID) -> Bool {
        queue.sync {
            let existed = vendors.removeValue(forKey: id) != nil
            return existed
        }
    }
}

// Real data source adapter (persists to UserDefaults as a basic example)
final class RealVendorStorageAdapter: VendorStorageProtocol {
    private let defaults = UserDefaults.standard
    private let storageKey = "RealVendorStorageAdapter.vendors"
    private let queue = DispatchQueue(label: "RealVendorStorageAdapterQueue")

    private func loadAll() -> [VendorDomain] {
        queue.sync {
            guard let data = defaults.data(forKey: storageKey) else { return [] }
            do {
                let decoder = JSONDecoder()
                let items = try decoder.decode([VendorDomain].self, from: data)
                return items
            } catch {
                return []
            }
        }
    }

    private func saveAll(_ items: [VendorDomain]) {
        queue.sync {
            do {
                let encoder = JSONEncoder()
                let data = try encoder.encode(items)
                defaults.set(data, forKey: storageKey)
            } catch {
                // ignore for simplicity
            }
        }
    }

    var count: Int {
        loadAll().count
    }

    func fetchAll() -> [VendorDomain] {
        loadAll()
    }

    func get(byId id: UUID) -> VendorDomain? {
        loadAll().first { $0.id == id }
    }

    func create(_ vendor: VendorDomain) -> VendorDomain {
        var items = loadAll()
        // If exists, overwrite for this simple adapter behavior; real implementations should handle conflicts
        if let index = items.firstIndex(where: { $0.id == vendor.id }) {
            items[index] = vendor
        } else {
            items.append(vendor)
        }
        saveAll(items)
        return vendor
    }

    func update(_ vendor: VendorDomain) -> VendorDomain? {
        var items = loadAll()
        guard let idx = items.firstIndex(where: { $0.id == vendor.id }) else { return nil }
        items[idx] = vendor
        saveAll(items)
        return vendor
    }

    func delete(byId id: UUID) -> Bool {
        var items = loadAll()
        let originalCount = items.count
        items.removeAll { $0.id == id }
        if items.count != originalCount {
            saveAll(items)
            return true
        }
        return false
    }
}

// MARK: - KPI Publisher and Errors
enum VendorsRepoError: Error {
    case notFound
    case duplicateId
}

 // MARK: - Vendors Repo Protocol Extension (Concrete In-Memory Implementation)
final class InMemoryVendorsRepo<Storage: VendorStorageProtocol>: VendorsRepoProtocol {
    typealias DomainModel = VendorDomain
    typealias UIModel = VendorUI
    typealias Mapper = VendorMapper

    let mapper: Mapper = VendorMapper()

    private let storage: Storage
    private let storageQueue = DispatchQueue(label: "VendorsRepo_StorageQueue")
    private let _countSubject = CurrentValueSubject<Int, Never>(0)

    init(storage: Storage) {
        self.storage = storage
        self._countSubject.send(storage.count)
    }

    var vendorCountPublisher: AnyPublisher<Int, Never> {
        _countSubject.eraseToAnyPublisher()
    }

    func fetchAllVendors() async throws -> [UIModel] {
        try await withCheckedThrowingContinuation { cont in
            storageQueue.async {
                let domains = self.storage.fetchAll()
                let ui = domains.map { self.mapper.toUI($0) }
                cont.resume(returning: ui)
            }
        }
    }

    func createVendor(_ vendor: DomainModel) async throws -> DomainModel {
        try await withCheckedThrowingContinuation { cont in
            storageQueue.async {
                if self.storage.get(byId: vendor.id) != nil {
                    cont.resume(throwing: VendorsRepoError.duplicateId)
                    return
                }
                let created = self.storage.create(vendor)
                self._countSubject.send(self.storage.count)
                cont.resume(returning: created)
            }
        }
    }

    func updateVendor(_ vendor: DomainModel) async throws -> DomainModel {
        try await withCheckedThrowingContinuation { cont in
            storageQueue.async {
                guard self.storage.get(byId: vendor.id) != nil else {
                    cont.resume(throwing: VendorsRepoError.notFound)
                    return
                }
                if let updated = self.storage.update(vendor) {
                    self._countSubject.send(self.storage.count)
                    cont.resume(returning: updated)
                } else {
                    cont.resume(throwing: VendorsRepoError.notFound)
                }
            }
        }
    }

    func deleteVendor(byId id: UUID) async throws {
        try await withCheckedThrowingContinuation { cont in
            storageQueue.async {
                if self.storage.delete(byId: id) {
                    self._countSubject.send(self.storage.count)
                    cont.resume()
                } else {
                    cont.resume(throwing: VendorsRepoError.notFound)
                }
            }
        }
    }

    func getVendor(byId id: UUID) async throws -> DomainModel? {
        try await withCheckedThrowingContinuation { cont in
            storageQueue.async {
                let domain = self.storage.get(byId: id)
                cont.resume(returning: domain)
            }
        }
    }
}