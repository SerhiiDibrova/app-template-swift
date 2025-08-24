package MasterCategoriesRepo

import Foundation

public struct MasterCategory: Codable, Equatable {
    public let id: Int
    public var name: String
    public var description: String?

    public init(id: Int, name: String, description: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
    }
}

public protocol MasterCategoriesRepo {
    func getAll() -> [MasterCategory]
    func getById(_ id: Int) -> MasterCategory?
    func add(_ category: MasterCategory) -> MasterCategory
    func update(_ category: MasterCategory) -> Bool
    func delete(id: Int) -> Bool
}