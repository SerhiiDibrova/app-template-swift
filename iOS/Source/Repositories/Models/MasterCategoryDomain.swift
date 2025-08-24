import Foundation

public struct MasterCategoryDomain: Identifiable, Equatable, Codable {
    public let id: UUID
    public let name: String
    public let createdDate: Date?

    public init(id: UUID, name: String, createdDate: Date? = nil) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
    }

    public init(name: String, createdDate: Date? = nil) {
        self.init(id: UUID(), name: name, createdDate: createdDate)
    }
}