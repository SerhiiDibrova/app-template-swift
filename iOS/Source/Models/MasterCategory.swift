import Foundation

public struct MasterCategory: Codable, Equatable {
    public var id: Int
    public var name: String
    public var description: String
    public var isActive: Bool

    public init(id: Int, name: String, description: String, isActive: Bool) {
        self.id = id
        self.name = name
        self.description = description
        self.isActive = isActive
    }
}