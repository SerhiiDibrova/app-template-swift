import Foundation

public struct MasterCategoryDomain {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol MasterCategoriesRepo {
    func getAllMasterCategories(completion: @escaping (Result<[MasterCategoryDomain], Error>) -> Void)
}

public enum MasterCategoriesRepoError: Error {
    case unknown
}

public final class MockMasterCategoriesRepo: MasterCategoriesRepo {
    public init() {}

    public func getAllMasterCategories(completion: @escaping (Result<[MasterCategoryDomain], Error>) -> Void) {
        let sample = [
            MasterCategoryDomain(id: "electronics", name: "Electronics"),
            MasterCategoryDomain(id: "home", name: "Home & Living"),
            MasterCategoryDomain(id: "fashion", name: "Fashion"),
            MasterCategoryDomain(id: "sports", name: "Sports")
        ]
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.3) {
            completion(.success(sample))
        }
    }
}