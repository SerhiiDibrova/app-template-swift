import Foundation

public struct CategoryUIModel: Identifiable {
    public let id: String
    public let name: String
    public let isActive: Bool
    public let summary: String?

    public init(id: String, name: String, isActive: Bool, summary: String? = nil) {
        self.id = id
        self.name = name
        self.isActive = isActive
        self.summary = summary
    }

    public init(domain: CategoryDomain) {
        self.id = domain.id
        self.name = domain.name
        self.isActive = domain.isActive
        self.summary = domain.summary
    }
}