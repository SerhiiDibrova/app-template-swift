import Foundation

struct Category {
    let id: String
    var name: String
    var isActive: Bool
}

struct CategoryUIModel {
    let id: String
    let displayName: String
}

protocol CategoryRepository {
    func fetchAll() -> Result<[Category], Error>
    func fetchAllAsync(_ completion: @escaping (Result<[Category], Error>) -> Void)

    func create(_ category: Category) -> Result<Category, Error>
    func createAsync(_ category: Category, completion: @escaping (Result<Category, Error>) -> Void)

    func update(_ category: Category) -> Result<Category, Error>
    func updateAsync(_ category: Category, completion: @escaping (Result<Category, Error>) -> Void)

    func delete(_ id: String) -> Result<Void, Error>
    func deleteAsync(_ id: String, completion: @escaping (Result<Void, Error>) -> Void)
}

protocol CategoryMapper {
    func map(_ domain: Category) -> CategoryUIModel
    func map(_ domains: [Category]) -> [CategoryUIModel]
}

enum RepositoryError: Error {
    case notFound
    case duplicate
    case unknown
}

enum InteractorError: Error {
    case invalidName
}

class InMemoryCategoryRepository: CategoryRepository {
    private var storage: [String: Category] = [:]

    init(initial: [Category] = []) {
        for c in initial {
            storage[c.id] = c
        }
    }

    func fetchAll() -> Result<[Category], Error> {
        return .success(Array(storage.values))
    }

    func fetchAllAsync(_ completion: @escaping (Result<[Category], Error>) -> Void) {
        DispatchQueue.global().async {
            completion(self.fetchAll())
        }
    }

    func create(_ category: Category) -> Result<Category, Error> {
        if storage[category.id] != nil {
            return .failure(RepositoryError.duplicate)
        }
        storage[category.id] = category
        return .success(category)
    }

    func createAsync(_ category: Category, completion: @escaping (Result<Category, Error>) -> Void) {
        DispatchQueue.global().async {
            completion(self.create(category))
        }
    }

    func update(_ category: Category) -> Result<Category, Error> {
        guard storage[category.id] != nil else {
            return .failure(RepositoryError.notFound)
        }
        storage[category.id] = category
        return .success(category)
    }

    func updateAsync(_ category: Category, completion: @escaping (Result<Category, Error>) -> Void) {
        DispatchQueue.global().async {
            completion(self.update(category))
        }
    }

    func delete(_ id: String) -> Result<Void, Error> {
        guard storage[id] != nil else {
            return .failure(RepositoryError.notFound)
        }
        storage.removeValue(forKey: id)
        return .success(())
    }

    func deleteAsync(_ id: String, completion: @escaping (Result<Void, Error>) -> Void) {
        DispatchQueue.global().async {
            completion(self.delete(id))
        }
    }
}

class SimpleCategoryMapper: CategoryMapper {
    func map(_ domain: Category) -> CategoryUIModel {
        CategoryUIModel(id: domain.id, displayName: domain.name)
    }

    func map(_ domains: [Category]) -> [CategoryUIModel] {
        domains.map { map($0) }
    }
}

protocol CategoryFormMainInteractorOutput: AnyObject {
    func didFetchCategories(_ categories: [CategoryUIModel])
    func didCreateCategory(_ category: CategoryUIModel)
    func didUpdateCategory(_ category: CategoryUIModel)
    func didDeleteCategory(withId id: String)
    func showError(_ error: Error)
}

class CategoryFormMainInteractor {
    private let repository: CategoryRepository
    private let mapper: CategoryMapper?
    weak var output: CategoryFormMainInteractorOutput?

    init(repository: CategoryRepository, mapper: CategoryMapper? = nil) {
        self.repository = repository
        self.mapper = mapper
    }

    private func map(_ domain: Category) -> CategoryUIModel {
        if let m = mapper {
            return m.map(domain)
        } else {
            return CategoryUIModel(id: domain.id, displayName: domain.name)
        }
    }

    private func map(_ domains: [Category]) -> [CategoryUIModel] {
        if let m = mapper {
            return m.map(domains)
        } else {
            return domains.map { CategoryUIModel(id: $0.id, displayName: $0.name) }
        }
    }

    // Synchronous fetch
    func fetchAllCategoriesSync() {
        switch repository.fetchAll() {
        case .success(let domains):
            let ui = map(domains)
            output?.didFetchCategories(ui)
        case .failure(let error):
            output?.showError(error)
        }
    }

    // Asynchronous fetch
    func fetchAllCategories() {
        repository.fetchAllAsync { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let domains):
                let ui = self.map(domains)
                self.output?.didFetchCategories(ui)
            case .failure(let error):
                self.output?.showError(error)
            }
        }
    }

    func createCategory(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            output?.showError(InteractorError.invalidName)
            return
        }
        let newCategory = Category(id: UUID().uuidString, name: trimmed, isActive: true)
        switch repository.create(newCategory) {
        case .success(let cat):
            let ui = map([cat]).first!
            output?.didCreateCategory(ui)
        case .failure(let error):
            output?.showError(error)
        }
    }

    func createCategoryAsync(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            output?.showError(InteractorError.invalidName)
            return
        }
        let newCategory = Category(id: UUID().uuidString, name: trimmed, isActive: true)
        repository.createAsync(newCategory) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let cat):
                let ui = self.map([cat]).first!
                self.output?.didCreateCategory(ui)
            case .failure(let error):
                self.output?.showError(error)
            }
        }
    }

    func updateCategory(category: Category) {
        let trimmed = category.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            output?.showError(InteractorError.invalidName)
            return
        }
        var updated = category
        updated.name = trimmed
        switch repository.update(updated) {
        case .success(let cat):
            let ui = map([cat]).first!
            output?.didUpdateCategory(ui)
        case .failure(let error):
            output?.showError(error)
        }
    }

    func updateCategoryAsync(category: Category) {
        let trimmed = category.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            output?.showError(InteractorError.invalidName)
            return
        }
        var updated = category
        updated.name = trimmed
        repository.updateAsync(updated) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let cat):
                let ui = self.map([cat]).first!
                self.output?.didUpdateCategory(ui)
            case .failure(let error):
                self.output?.showError(error)
            }
        }
    }

    func deleteCategory(withId id: String) {
        switch repository.delete(id) {
        case .success:
            output?.didDeleteCategory(withId: id)
        case .failure(let error):
            output?.showError(error)
        }
    }

    func deleteCategoryAsync(withId id: String) {
        repository.deleteAsync(id) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                self.output?.didDeleteCategory(withId: id)
            case .failure(let error):
                self.output?.showError(error)
            }
        }
    }
}