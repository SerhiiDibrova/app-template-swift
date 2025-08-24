import Foundation

public struct MasterCategory: Identifiable, Equatable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol MasterCategoryRepoProtocol {
    func fetchAll(completion: @escaping ([MasterCategory]) -> Void)
    func fetchById(id: String, completion: @escaping (MasterCategory?) -> Void)
}

public final class InMemoryMasterCategoryRepo: MasterCategoryRepoProtocol {

    private var categories: [MasterCategory] = [
        MasterCategory(id: "electronics", name: "Electronics"),
        MasterCategory(id: "home_living", name: "Home & Living")
    ]

    private let queue = DispatchQueue(label: "com.example.InMemoryMasterCategoryRepo")

    public init() {}

    public func fetchAll(completion: @escaping ([MasterCategory]) -> Void) {
        queue.async { [weak self] in
            guard let strongSelf = self else { return }
            completion(strongSelf.categories)
        }
    }

    public func fetchById(id: String, completion: @escaping (MasterCategory?) -> Void) {
        queue.async { [weak self] in
            guard let strongSelf = self else { return }
            let item = strongSelf.categories.first { $0.id == id }
            completion(item)
        }
    }
}