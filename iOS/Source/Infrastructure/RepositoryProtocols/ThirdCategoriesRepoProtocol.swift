package ThirdCategoriesRepo

import Foundation

public protocol ThirdCategoriesRepoProtocol {
    associatedtype DomainModel
    associatedtype UIModel

    // Basic CRUD operations for ThirdCategory domain
    func fetchAllThirdCategories() async throws -> [DomainModel]
    func fetchThirdCategory(byId id: String) async throws -> DomainModel?
    func createThirdCategory(_ model: DomainModel) async throws -> DomainModel
    func updateThirdCategory(_ model: DomainModel) async throws -> DomainModel
    func deleteThirdCategory(byId id: String) async throws

    // UI mapping support via FillEntityMapper
    func fetchAllThirdCategories<M: FillEntityMapper>(mapper: M) async throws -> [M.UI]
        where M.Domain == DomainModel, M.UI == UIModel

    // Direct mapping helpers
    func mapToUI(_ domain: DomainModel) -> UIModel
    func mapToDomain(_ ui: UIModel) -> DomainModel

    // KPI integration support
    func fetchAllThirdCategoriesForKPIs() async throws -> [DomainModel]
}

public struct ThirdCategoryDomain {
    public var id: String
    public var name: String
    public var description: String?
    public var kpi: Double?
    
    public init(id: String, name: String, description: String? = nil, kpi: Double? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.kpi = kpi
    }
}

public struct ThirdCategoryUI {
    public var id: String
    public var title: String
    public var details: String?
    public var kpi: Double?
    
    public init(id: String, title: String, details: String? = nil, kpi: Double? = nil) {
        self.id = id
        self.title = title
        self.details = details
        self.kpi = kpi
    }
}

// In-memory repository implementation
public final class InMemoryThirdCategoriesRepo: ThirdCategoriesRepoProtocol {
    public typealias DomainModel = ThirdCategoryDomain
    public typealias UIModel = ThirdCategoryUI

    private var storage: [String: DomainModel] = [:]
    private var kpiStore: [String: Double] = [:]

    public init() {}

    // CRUD
    public func fetchAllThirdCategories() async throws -> [DomainModel] {
        return Array(storage.values)
    }

    public func fetchThirdCategory(byId id: String) async throws -> DomainModel? {
        return storage[id]
    }

    public func createThirdCategory(_ model: DomainModel) async throws -> DomainModel {
        storage[model.id] = model
        if let k = model.kpi {
            kpiStore[model.id] = k
        }
        return model
    }

    public func updateThirdCategory(_ model: DomainModel) async throws -> DomainModel {
        storage[model.id] = model
        if let k = model.kpi {
            kpiStore[model.id] = k
        } else {
            kpiStore[model.id] = nil
        }
        return model
    }

    public func deleteThirdCategory(byId id: String) async throws {
        storage.removeValue(forKey: id)
        kpiStore.removeValue(forKey: id)
    }

    // UI mapping via mapper
    public func fetchAllThirdCategories<M: FillEntityMapper>(mapper: M) async throws -> [M.UI] where M.Domain == DomainModel, M.UI == UIModel {
        return storage.values.map { mapToUI($0) }
    }

    // Direct mapping
    public func mapToUI(_ domain: DomainModel) -> UIModel {
        return UIModel(id: domain.id, title: domain.name, details: domain.description, kpi: domain.kpi)
    }

    public func mapToDomain(_ ui: UIModel) -> DomainModel {
        return DomainModel(id: ui.id, name: ui.title, description: ui.details, kpi: ui.kpi)
    }

    // KPI integration
    public func fetchAllThirdCategoriesForKPIs() async throws -> [DomainModel] {
        var updated: [DomainModel] = []
        for (id, domain) in storage {
            var enriched = domain
            if let k = kpiStore[id] {
                enriched.kpi = k
            }
            updated.append(enriched)
        }
        for item in updated {
            storage[item.id] = item
        }
        return updated
    }
}