package BrandManagement
import Foundation

struct BrandEntity: Equatable {
    let id: UUID
    var code: String
    var name: String
    var description: String?
}

enum AppError: Error, LocalizedError {
    case notFound
    case alreadyExists
    case invalidInput(String)
    case persistenceError(String)

    var errorDescription: String? {
        switch self {
        case .notFound:
            return NSLocalizedString("Brand not found.", comment: "")
        case .alreadyExists:
            return NSLocalizedString("Brand already exists.", comment: "")
        case .invalidInput(let msg):
            return NSLocalizedString(msg, comment: "")
        case .persistenceError(let msg):
            return NSLocalizedString(msg, comment: "")
        }
    }
}

protocol BrandRepositoryProtocol {
    func getAllBrands() throws -> [BrandEntity]
    func addBrand(_ brand: BrandEntity) throws -> BrandEntity
    func updateBrand(_ brand: BrandEntity) throws -> BrandEntity
    func deleteBrand(by id: UUID) throws
    func isBrandCodeExists(_ code: String, excludingId: UUID?) -> Bool
    func searchBrands(_ query: String) -> [BrandEntity]
}

class InMemoryBrandRepository: BrandRepositoryProtocol {
    private var storage: [UUID: BrandEntity] = [:]

    init(initialBrands: [BrandEntity] = []) {
        for brand in initialBrands {
            storage[brand.id] = brand
        }
    }

    func getAllBrands() throws -> [BrandEntity] {
        return Array(storage.values)
    }

    func addBrand(_ brand: BrandEntity) throws -> BrandEntity {
        if isBrandCodeExists(brand.code, excludingId: nil) {
            throw AppError.alreadyExists
        }
        storage[brand.id] = brand
        return brand
    }

    func updateBrand(_ brand: BrandEntity) throws -> BrandEntity {
        guard storage[brand.id] != nil else {
            throw AppError.notFound
        }
        if isBrandCodeExists(brand.code, excludingId: brand.id) {
            throw AppError.alreadyExists
        }
        storage[brand.id] = brand
        return brand
    }

    func deleteBrand(by id: UUID) throws {
        guard storage[id] != nil else {
            throw AppError.notFound
        }
        storage.removeValue(forKey: id)
    }

    func isBrandCodeExists(_ code: String, excludingId: UUID?) -> Bool {
        for (id, brand) in storage {
            if brand.code.compare(code, options: .caseInsensitive) == .orderedSame {
                if let exId = excludingId, exId == id {
                    continue
                }
                return true
            }
        }
        return false
    }

    func searchBrands(_ query: String) -> [BrandEntity] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return Array(storage.values)
        }
        let lower = trimmed.lowercased()
        return storage.values.filter { brand in
            brand.code.lowercased().contains(lower) ||
            brand.name.lowercased().contains(lower) ||
            (brand.description?.lowercased().contains(lower) ?? false)
        }
    }
}