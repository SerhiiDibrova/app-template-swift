import Foundation

public struct ThirdCategoryDomain: Codable, Equatable {
    public let id: UUID
    public let masterCategoryId: UUID
    public let name: String
    public let description: String?
    public let createdDate: Date?

    public init(
        id: UUID,
        masterCategoryId: UUID,
        name: String,
        description: String? = nil,
        createdDate: Date? = nil
    ) {
        self.id = id
        self.masterCategoryId = masterCategoryId
        self.name = name
        self.description = description
        self.createdDate = createdDate
    }
}