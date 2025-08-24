import Foundation

public struct CategoryDomain: Identifiable {
    public let id: UUID
    public let name: String
    public let description: String?
    public let isActive: Bool
    public let createdAt: Date
    public let updatedAt: Date

    public init(id: UUID, name: String, description: String?, isActive: Bool, createdAt: Date, updatedAt: Date) {
        self.id = id
        self.name = name
        self.description = description
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public init?(name: String, description: String? = nil, isActive: Bool = true, createdAt: Date? = nil, updatedAt: Date? = nil) {
        guard CategoryDomain.isValidName(name) else { return nil }
        self.id = UUID()
        self.name = name
        self.description = description
        self.isActive = isActive
        let now = createdAt ?? Date()
        self.createdAt = now
        self.updatedAt = updatedAt ?? now
    }

    public func withUpdated(name: String? = nil, description: String? = nil, isActive: Bool? = nil, updatedAt: Date? = nil) -> CategoryDomain {
        if let newName = name {
            precondition(CategoryDomain.isValidName(newName), "Invalid category name")
        }
        return CategoryDomain(
            id: self.id,
            name: name ?? self.name,
            description: description ?? self.description,
            isActive: isActive ?? self.isActive,
            createdAt: self.createdAt,
            updatedAt: updatedAt ?? Date()
        )
    }

    internal static func isValidName(_ name: String) -> Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed.count <= 100
    }
}