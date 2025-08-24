import Foundation

public struct SecondCategory: Identifiable, Equatable {
    public let id: String
    public var name: String

    public init(id: String = UUID().uuidString, name: String) {
        self.id = id
        self.name = name
    }
}

public protocol SecondCategoryRepoProtocol {
    func fetchAll() -> [SecondCategory]
    func create(_ entity: SecondCategory) -> Result<SecondCategory, Error>
    func update(_ entity: SecondCategory) -> Result<SecondCategory, Error>
    func delete(id: String) -> Result<Void, Error>
}