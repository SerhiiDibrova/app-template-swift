import Foundation

public struct SecondCategory {
    public let id: String
    public let name: String
    public let masterCategoryId: String?
    
    public init(id: String, name: String, masterCategoryId: String? = nil) {
        self.id = id
        self.name = name
        self.masterCategoryId = masterCategoryId
    }
}

public func filterGeneric<T>(
    all: [T],
    searchText: String,
    masterId: String?,
    nameSelector: (T) -> String,
    masterIdSelector: (T) -> String?
) -> [T] {
    let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    let hasQuery = !trimmed.isEmpty
    return all.filter { item in
        let matchesName: Bool
        if hasQuery {
            let name = nameSelector(item)
            matchesName = name.range(of: trimmed, options: [.caseInsensitive], locale: Locale.current) != nil
        } else {
            matchesName = true
        }
        let itemMaster = masterIdSelector(item)
        let matchesMaster = masterId == nil ? true : (itemMaster == masterId)
        return matchesName && matchesMaster
    }
}

public func filterSecondCategories(all: [SecondCategory], searchText: String, masterCategoryId: String?) -> [SecondCategory] {
    return filterGeneric(
        all: all,
        searchText: searchText,
        masterId: masterCategoryId,
        nameSelector: { $0.name },
        masterIdSelector: { $0.masterCategoryId }
    )
}

#if canImport(XCTest)
import XCTest

final class QueryFilterTests: XCTestCase {
    func testEmptySearchReturnsAllNoMaster() {
        let items = [
            SecondCategory(id: "1", name: "Alpha"),
            SecondCategory(id: "2", name: "Beta", masterCategoryId: "m1"),
            SecondCategory(id: "3", name: "Gamma", masterCategoryId: "m2")
        ]
        let result = filterSecondCategories(all: items, searchText: "", masterCategoryId: nil)
        XCTAssertEqual(result.count, items.count)
        for i in 0..<items.count {
            XCTAssertEqual(result[i].id, items[i].id)
            XCTAssertEqual(result[i].name, items[i].name)
            XCTAssertEqual(result[i].masterCategoryId, items[i].masterCategoryId)
        }
    }

    func testWhitespaceOnlySearchReturnsAllSame() {
        let items = [
            SecondCategory(id: "1", name: "Alpha"),
            SecondCategory(id: "2", name: "Beta")
        ]
        let result = filterSecondCategories(all: items, searchText: "   ", masterCategoryId: nil)
        XCTAssertEqual(result.count, items.count)
        for i in 0..<items.count {
            XCTAssertEqual(result[i].id, items[i].id)
        }
    }

    func testMasterCategoryFilterApplied() {
        let items = [
            SecondCategory(id: "1", name: "Apple", masterCategoryId: "f1"),
            SecondCategory(id: "2", name: "Apricot", masterCategoryId: "f2"),
            SecondCategory(id: "3", name: "Banana", masterCategoryId: "f1")
        ]
        let result = filterSecondCategories(all: items, searchText: "ap", masterCategoryId: "f1")
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].id, "1")
        XCTAssertEqual(result[0].name, "Apple")
        XCTAssertEqual(result[0].masterCategoryId, "f1")
    }

    func testLocaleAwareSearch() {
        let items = [
            SecondCategory(id: "1", name: "Schön", masterCategoryId: nil),
            SecondCategory(id: "2", name: "Shon", masterCategoryId: nil)
        ]
        let result = filterSecondCategories(all: items, searchText: "ön", masterCategoryId: nil)
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].id, "1")
        XCTAssertEqual(result[0].name, "Schön")
    }
}
#endif