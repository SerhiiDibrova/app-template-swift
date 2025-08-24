import Foundation

class InMemorySecondCategoryRepo: SecondCategoryRepoProtocol {
    private var categories: [SecondCategory] = []

    init() {
        seedData()
    }

    private func seedData() {
        categories = [
            SecondCategory(code: "SC-001", name: "Beverages", masterCategoryId: "MC-01"),
            SecondCategory(code: "SC-002", name: "Snacks", masterCategoryId: "MC-01"),
            SecondCategory(code: "SC-003", name: "Dairy", masterCategoryId: "MC-02")
        ]
    }

    func fetchAll() -> Result<[SecondCategory], Error> {
        return .success(categories)
    }

    func create(_ category: SecondCategory) -> Result<SecondCategory, Error> {
        let exists = categories.contains { $0.name == category.name && $0.masterCategoryId == category.masterCategoryId }
        if exists {
            return .failure(RepoError.duplicate)
        }
        categories.append(category)
        return .success(category)
    }

    func update(_ category: SecondCategory) -> Result<SecondCategory, Error> {
        guard let index = categories.firstIndex(where: { $0.code == category.code }) else {
            return .failure(RepoError.notFound)
        }
        let otherWithSameCodeExists = categories.enumerated().contains { (idx, c) in idx != index && c.code == category.code }
        if otherWithSameCodeExists {
            return .failure(RepoError.duplicate)
        }
        categories[index] = category
        return .success(category)
    }

    func delete(byCode code: String) -> Result<Void, Error> {
        if let index = categories.firstIndex(where: { $0.code == code }) {
            categories.remove(at: index)
            return .success(())
        } else {
            return .failure(RepoError.notFound)
        }
    }
}

enum RepoError: Error {
    case notFound
    case duplicate
}