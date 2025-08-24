import Foundation
import XCTest

// MARK: - Domain Models

struct BrandEntity {
    var id: String
    var name: String
    var code: String
    var isActive: Bool
}

struct BrandUIModel {
    var id: String?
    var name: String
    var code: String
}

// MARK: - Mapping

final class FillEntity {
    static func fill(_ entity: inout BrandEntity, from ui: BrandUIModel) {
        if let uiId = ui.id {
            entity.id = uiId
        }
        entity.name = ui.name
        entity.code = ui.code
        entity.isActive = true
    }

    static func toUIModel(_ entity: BrandEntity) -> BrandUIModel {
        return BrandUIModel(id: entity.id, name: entity.name, code: entity.code)
    }
}

// MARK: - Repository Protocol and In-Memory Implementation

protocol BrandRepository {
    func add(_ brand: BrandEntity)
    func update(_ brand: BrandEntity)
    func remove(byId id: String)
    func find(byId id: String) -> BrandEntity?
    func find(byCode code: String) -> BrandEntity?
    func all() -> [BrandEntity]
}

class InMemoryBrandRepository: BrandRepository {
    private var storage: [String: BrandEntity] = [:]

    func add(_ brand: BrandEntity) {
        storage[brand.id] = brand
    }

    func update(_ brand: BrandEntity) {
        storage[brand.id] = brand
    }

    func remove(byId id: String) {
        storage.removeValue(forKey: id)
    }

    func find(byId id: String) -> BrandEntity? {
        return storage[id]
    }

    func find(byCode code: String) -> BrandEntity? {
        return storage.values.first { $0.code == code }
    }

    func all() -> [BrandEntity] {
        return Array(storage.values)
    }
}

// MARK: - Validation / Code Generation

class BrandCodeGenerator {
    static func generateUniqueCode(existingCodes: Set<String>, base: String = "BRD") -> String {
        var index = 1
        while true {
            let code = String(format: "%@-%04d", base, index)
            if !existingCodes.contains(code) {
                return code
            }
            index += 1
        }
    }
}

// MARK: - Unit Tests

final class BrandManagementTests: XCTestCase {

    func testMappingUIToEntityAndBack() {
        let ui = BrandUIModel(id: "b1", name: "Acme Brand", code: "BRD-0001")
        var entity = BrandEntity(id: "b1", name: "", code: "", isActive: false)

        FillEntity.fill(&entity, from: ui)

        XCTAssertEqual(entity.id, "b1")
        XCTAssertEqual(entity.name, "Acme Brand")
        XCTAssertEqual(entity.code, "BRD-0001")
        XCTAssertTrue(entity.isActive)

        let mappedUI = FillEntity.toUIModel(entity)
        XCTAssertEqual(mappedUI.id, "b1")
        XCTAssertEqual(mappedUI.name, "Acme Brand")
        XCTAssertEqual(mappedUI.code, "BRD-0001")
    }

    func testInMemoryRepositoryConforms() {
        let repo = InMemoryBrandRepository()

        let brand = BrandEntity(id: "1", name: "Acme", code: "BRD-0001", isActive: true)
        repo.add(brand)

        if let byId = repo.find(byId: "1") {
            XCTAssertEqual(byId.name, "Acme")
            XCTAssertEqual(byId.code, "BRD-0001")
        } else {
            XCTFail("Brand should be found by id")
        }

        let byCode = repo.find(byCode: "BRD-0001")
        XCTAssertNotNil(byCode)
        XCTAssertEqual(byCode?.id, "1")

        var updated = brand
        updated.name = "Acme Updated"
        repo.update(updated)

        if let byId2 = repo.find(byId: "1") {
            XCTAssertEqual(byId2.name, "Acme Updated")
        } else {
            XCTFail("Brand should be found after update")
        }

        repo.remove(byId: "1")
        XCTAssertNil(repo.find(byId: "1"))
    }

    func testUniqueCodeGeneration() {
        let existing: Set<String> = ["BRD-0001", "BRD-0002", "BRD-0003"]
        let newCode = BrandCodeGenerator.generateUniqueCode(existingCodes: existing)
        XCTAssertEqual(newCode, "BRD-0004")

        let noExisting = BrandCodeGenerator.generateUniqueCode(existingCodes: Set<String>())
        XCTAssertEqual(noExisting, "BRD-0001")
    }
}

// MARK: - Test Runner (SwiftPM / Xcode)

#if !os(Linux)
BrandManagementTests.defaultTestSuite.run()
#endif