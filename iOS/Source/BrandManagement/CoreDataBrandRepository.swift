import Foundation
import CoreData

public final class CoreDataBrandRepository: BrandRepositoryProtocol {
    private let entityName = "Brand"
    private let containerName: String
    private let useCoreData: Bool
    private let persistentContainer: NSPersistentContainer?
    private let inMemoryRepo: InMemoryBrandRepository?

    public init(modelName: String = "BrandModel") {
        self.containerName = modelName
        if let container = CoreDataBrandRepository.createContainer(name: modelName) {
            self.persistentContainer = container
            self.useCoreData = true
            self.inMemoryRepo = nil
        } else {
            self.persistentContainer = nil
            self.useCoreData = false
            self.inMemoryRepo = InMemoryBrandRepository()
        }
    }

    private static func createContainer(name: String) -> NSPersistentContainer? {
        let container = NSPersistentContainer(name: name)
        var loadError: Error?
        let semaphore = DispatchSemaphore(value: 0)
        container.loadPersistentStores { _, error in
            if let e = error {
                loadError = e
            }
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 5)
        if loadError != nil {
            return nil
        }
        return container
    }

    private func brandFromMO(_ mo: NSManagedObject) -> BrandEntity? {
        guard let id = mo.value(forKey: "id") as? UUID else { return nil }
        let name = mo.value(forKey: "name") as? String ?? ""
        let code = mo.value(forKey: "code") as? String ?? ""
        return BrandEntity(id: id, name: name, code: code)
    }

    private func fetchAllFromContext() -> [BrandEntity] {
        guard let container = persistentContainer else { return [] }
        var result: [BrandEntity] = []
        container.viewContext.performAndWait {
            let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
            do {
                let mos = try container.viewContext.fetch(request)
                result = mos.compactMap { self.brandFromMO($0) }
            } catch {
                result = []
            }
        }
        return result
    }

    public func getAllBrands() -> [BrandEntity] {
        if useCoreData {
            return fetchAllFromContext()
        } else {
            return inMemoryRepo?.getAllBrands() ?? []
        }
    }

    public func addBrand(_ brand: BrandEntity) -> Bool {
        if useCoreData {
            guard let container = persistentContainer else { return false }
            var success = false
            container.viewContext.performAndWait {
                // Check for code uniqueness outside of any nested context calls
                let checkRequest = NSFetchRequest<NSFetchRequestResult>(entityName: self.entityName)
                checkRequest.predicate = NSPredicate(format: "code == %@", brand.code)
                do {
                    let count = try container.viewContext.count(for: checkRequest)
                    if count > 0 {
                        success = false
                        return
                    }
                    guard let entity = NSEntityDescription.entity(forEntityName: self.entityName, in: container.viewContext) else {
                        success = false
                        return
                    }
                    let mo = NSManagedObject(entity: entity, insertInto: container.viewContext)
                    mo.setValue(brand.id, forKey: "id")
                    mo.setValue(brand.name, forKey: "name")
                    mo.setValue(brand.code, forKey: "code")
                    do {
                        try container.viewContext.save()
                        success = true
                    } catch {
                        container.viewContext.rollback()
                        success = false
                    }
                } catch {
                    success = false
                }
            }
            return success
        } else {
            return inMemoryRepo?.addBrand(brand) ?? false
        }
    }

    public func updateBrand(_ brand: BrandEntity) -> Bool {
        if useCoreData {
            guard let container = persistentContainer else { return false }
            var success = false
            container.viewContext.performAndWait {
                // Ensure new code is not taken by another brand
                let checkRequest = NSFetchRequest<NSFetchRequestResult>(entityName: self.entityName)
                checkRequest.predicate = NSPredicate(format: "code == %@ AND NOT (id == %@)", brand.code, brand.id)
                do {
                    let count = try container.viewContext.count(for: checkRequest)
                    if count > 0 {
                        success = false
                        return
                    }
                    let fetch = NSFetchRequest<NSManagedObject>(entityName: self.entityName)
                    fetch.predicate = NSPredicate(format: "id == %@", brand.id)
                    if let mo = try container.viewContext.fetch(fetch).first {
                        mo.setValue(brand.name, forKey: "name")
                        mo.setValue(brand.code, forKey: "code")
                        do {
                            try container.viewContext.save()
                            success = true
                        } catch {
                            container.viewContext.rollback()
                            success = false
                        }
                    } else {
                        success = false
                    }
                } catch {
                    container.viewContext.rollback()
                    success = false
                }
            }
            return success
        } else {
            return inMemoryRepo?.updateBrand(brand) ?? false
        }
    }

    public func deleteBrand(by id: UUID) -> Bool {
        if useCoreData {
            guard let container = persistentContainer else { return false }
            var success = false
            container.viewContext.performAndWait {
                let fetch = NSFetchRequest<NSManagedObject>(entityName: self.entityName)
                fetch.predicate = NSPredicate(format: "id == %@", id)
                do {
                    if let mo = try container.viewContext.fetch(fetch).first {
                        container.viewContext.delete(mo)
                        do {
                            try container.viewContext.save()
                            success = true
                        } catch {
                            container.viewContext.rollback()
                            success = false
                        }
                    } else {
                        success = false
                    }
                } catch {
                    container.viewContext.rollback()
                    success = false
                }
            }
            return success
        } else {
            return inMemoryRepo?.deleteBrand(by: id) ?? false
        }
    }

    public func isBrandCodeExists(_ code: String, excludingId: UUID?) -> Bool {
        if useCoreData {
            return isBrandCodeExistsInContext(code, excludingId: excludingId)
        } else {
            return inMemoryRepo?.isBrandCodeExists(code, excludingId: excludingId) ?? false
        }
    }

    private func isBrandCodeExistsInContext(_ code: String, excludingId: UUID?) -> Bool {
        guard let container = persistentContainer else { return false }
        var exists = false
        container.viewContext.performAndWait {
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: self.entityName)
            var preds: [NSPredicate] = [NSPredicate(format: "code == %@", code)]
            if let ex = excludingId {
                preds.append(NSPredicate(format: "NOT (id == %@)", ex))
            }
            request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: preds)
            do {
                let count = try container.viewContext.count(for: request)
                exists = count > 0
            } catch {
                exists = false
            }
        }
        return exists
    }

    public func searchBrands(_ query: String) -> [BrandEntity] {
        if useCoreData {
            guard let container = persistentContainer else { return [] }
            var results: [BrandEntity] = []
            container.viewContext.performAndWait {
                let request = NSFetchRequest<NSManagedObject>(entityName: self.entityName)
                let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
                if !q.isEmpty {
                    request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
                        NSPredicate(format: "name CONTAINS[c] %@", q),
                        NSPredicate(format: "code CONTAINS[c] %@", q)
                    ])
                }
                do {
                    let mos = try container.viewContext.fetch(request)
                    results = mos.compactMap { self.brandFromMO($0) }
                } catch {
                    results = []
                }
            }
            return results
        } else {
            return inMemoryRepo?.searchBrands(query) ?? []
        }
    }
}