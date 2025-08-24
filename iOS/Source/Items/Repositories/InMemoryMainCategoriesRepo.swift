import Foundation

struct MainCategory: Identifiable, Equatable {
    let id: String
    var code: String
    var name: String
}

enum InMemoryRepoError: Error, LocalizedError {
    case duplicateCode
    case notFound

    var errorDescription: String? {
        switch self {
        case .duplicateCode:
            return "Code must be unique."
        case .notFound:
            return "Main category not found."
        }
    }
}

protocol MainCategoriesRepository {
    func fetchAll(completion: @escaping ([MainCategory]) -> Void)
    func add(_ category: MainCategory, completion: @escaping (Result<MainCategory, Error>) -> Void)
    func update(_ category: MainCategory, completion: @escaping (Result<MainCategory, Error>) -> Void)
    func delete(byId id: String, completion: @escaping (Bool) -> Void)
    func isCodeUnique(_ code: String) -> Bool
    var kpiCount: Int { get }
}

final class InMemoryMainCategoriesRepo: MainCategoriesRepository {
    private var categories: [MainCategory] = []
    private let accessQueue = DispatchQueue(label: "InMemoryMainCategoriesRepo.accessQueue")

    init(initialCategories: [MainCategory] = []) {
        self.categories = initialCategories
    }

    var kpiCount: Int {
        accessQueue.sync { categories.count }
    }

    func fetchAll(completion: @escaping ([MainCategory]) -> Void) {
        accessQueue.async {
            let snapshot = self.categories
            DispatchQueue.main.async {
                completion(snapshot)
            }
        }
    }

    func add(_ category: MainCategory, completion: @escaping (Result<MainCategory, Error>) -> Void) {
        accessQueue.async {
            if self.categories.contains(where: { $0.code == category.code }) {
                DispatchQueue.main.async {
                    completion(.failure(InMemoryRepoError.duplicateCode))
                }
                return
            }
            self.categories.append(category)
            DispatchQueue.main.async {
                completion(.success(category))
            }
        }
    }

    func update(_ category: MainCategory, completion: @escaping (Result<MainCategory, Error>) -> Void) {
        accessQueue.async {
            if let index = self.categories.firstIndex(where: { $0.id == category.id }) {
                let codeConflict = self.categories.contains(where: { $0.code == category.code && $0.id != category.id })
                if codeConflict {
                    DispatchQueue.main.async {
                        completion(.failure(InMemoryRepoError.duplicateCode))
                    }
                    return
                }
                self.categories[index] = category
                DispatchQueue.main.async {
                    completion(.success(category))
                }
            } else {
                DispatchQueue.main.async {
                    completion(.failure(InMemoryRepoError.notFound))
                }
            }
        }
    }

    func delete(byId id: String, completion: @escaping (Bool) -> Void) {
        accessQueue.async {
            if let idx = self.categories.firstIndex(where: { $0.id == id }) {
                self.categories.remove(at: idx)
                DispatchQueue.main.async {
                    completion(true)
                }
            } else {
                DispatchQueue.main.async {
                    completion(false)
                }
            }
        }
    }

    func isCodeUnique(_ code: String) -> Bool {
        accessQueue.sync {
            !self.categories.contains(where: { $0.code == code })
        }
    }
}