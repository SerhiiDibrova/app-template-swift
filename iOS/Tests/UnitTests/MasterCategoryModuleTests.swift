package MasterCategoryModuleTests

import XCTest

struct MasterCategoryDomain {
    let id: String
    let name: String
    let description: String
    let colorHex: String
    let isActive: Bool
    let sortIndex: Int
}

struct MasterCategoryUIModel {
    let id: String
    let name: String
    let description: String
    let colorHex: String
    let isActive: Bool
    let sortIndex: Int
}

class FillEntityMapper {
    func map(_ domain: MasterCategoryDomain) -> MasterCategoryUIModel {
        MasterCategoryUIModel(
            id: domain.id,
            name: domain.name,
            description: domain.description,
            colorHex: domain.colorHex,
            isActive: domain.isActive,
            sortIndex: domain.sortIndex
        )
    }
}

protocol MasterCategoryRepositoryProtocol {
    func fetchAll(completion: @escaping (Result<[MasterCategoryDomain], Error>) -> Void)
}

enum MockError: Error {
    case network
    case unknown
}

class MasterCategoryViewModel {
    private let repository: MasterCategoryRepositoryProtocol
    private let mapper = FillEntityMapper()
    private(set) var items: [MasterCategoryUIModel] = []
    var onError: ((String) -> Void)?

    init(repository: MasterCategoryRepositoryProtocol) {
        self.repository = repository
    }

    func loadData() {
        repository.fetchAll { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let domains):
                self.items = domains.map { self.mapper.map($0) }
            case .failure(_):
                self.onError?("Failed to load master categories")
            }
        }
    }

    func filter(_ query: String) -> [MasterCategoryUIModel] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return items }

        return items.filter { ui in
            let fields = [
                ui.id,
                ui.name,
                ui.description,
                ui.colorHex,
                String(ui.isActive),
                String(ui.sortIndex)
            ]
            let combined = fields.joined(separator: "|").lowercased()
            return combined.contains(q)
        }
    }
}

class MockRepository: MasterCategoryRepositoryProtocol {
    var result: Result<[MasterCategoryDomain], Error> = .success([])
    func fetchAll(completion: @escaping (Result<[MasterCategoryDomain], Error>) -> Void) {
        completion(result)
    }
}

final class MasterCategoryModuleTests: XCTestCase {

    func testFillEntityMapperMapsDomainToUIFields() {
        let domain = MasterCategoryDomain(
            id: "1",
            name: "Food",
            description: "Category of foods",
            colorHex: "#FF0000",
            isActive: true,
            sortIndex: 0
        )
        let mapper = FillEntityMapper()
        let ui = mapper.map(domain)

        XCTAssertEqual(ui.id, domain.id)
        XCTAssertEqual(ui.name, domain.name)
        XCTAssertEqual(ui.description, domain.description)
        XCTAssertEqual(ui.colorHex, domain.colorHex)
        XCTAssertEqual(ui.isActive, domain.isActive)
        XCTAssertEqual(ui.sortIndex, domain.sortIndex)
    }

    func testMasterCategoryViewModelFilteringAcrossAllFields() {
        // Prepare domains
        let domains = [
            MasterCategoryDomain(id: "A1", name: "Apples", description: "Red apples", colorHex: "#FF0000", isActive: true, sortIndex: 1),
            MasterCategoryDomain(id: "B2", name: "Banana", description: "Yellow fruit", colorHex: "#FFFF00", isActive: false, sortIndex: 2),
            MasterCategoryDomain(id: "C3", name: "Citrus", description: "Oranges and lemons", colorHex: "#FFA500", isActive: true, sortIndex: 3)
        ]
        let repo = MockRepository()
        repo.result = .success(domains)
        let vm = MasterCategoryViewModel(repository: repo)

        vm.loadData()

        // Ensure items are populated
        XCTAssertEqual(vm.items.count, domains.count)

        // Filter by name
        let byName = vm.filter("Apples")
        XCTAssertEqual(byName.count, 1)
        XCTAssertEqual(byName.first?.id, "A1")

        // Filter by color hex substring
        let byColor = vm.filter("FFFF")
        XCTAssertEqual(byColor.count, 1)
        XCTAssertEqual(byColor.first?.id, "B2")

        // Filter by empty query returns all
        let byEmpty = vm.filter("")
        XCTAssertEqual(byEmpty.count, domains.count)
    }

    func testLoadDataErrorPathInvokesOnError() {
        let repo = MockRepository()
        repo.result = .failure(MockError.network)
        let vm = MasterCategoryViewModel(repository: repo)

        var errorMessage: String?
        vm.onError = { msg in
            errorMessage = msg
        }

        vm.loadData()

        XCTAssertEqual(errorMessage, "Failed to load master categories")
    }
}