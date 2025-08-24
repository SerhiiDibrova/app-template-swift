import Foundation

public struct MasterCategory: Equatable {
    public let id: String
    public let name: String

    public init(id: String, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol MasterCategoryRepoProtocol {
    func fetchAll() -> [MasterCategory]
    func fetchById(id: String) -> MasterCategory?
}

public extension MasterCategoryRepoProtocol {
    public func fetchById(id: String) -> MasterCategory? { return nil }
}