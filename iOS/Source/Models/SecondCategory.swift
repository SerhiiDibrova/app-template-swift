import Foundation

public struct SecondCategory: Equatable, Hashable {
    public let id: String
    public let masterCategoryId: String
    public let name: String
    public let code: String?
    public let description: String?

    public init(id: String, masterCategoryId: String, name: String, code: String? = nil, description: String? = nil) {
        self.id = id
        self.masterCategoryId = masterCategoryId
        self.name = name
        self.code = code
        self.description = description
    }
}

public protocol SecondCategoryRepoProtocol {
    func create(_ category: SecondCategory)
    func update(_ category: SecondCategory)
    func delete(byId id: String)
    func fetch(byId id: String) -> SecondCategory?
    func fetchAll() -> [SecondCategory]
}