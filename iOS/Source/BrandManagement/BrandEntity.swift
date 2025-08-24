import Foundation

public protocol BrandUIModelProtocol {
    var brandCode: String { get }
    var brandName: String { get }
    var description: String { get }
    var isActive: Bool { get }
}

public struct BrandEntity: Codable, Equatable, Hashable {
    public var id: UUID?
    public var brandCode: String
    public var brandName: String
    public var description: String
    public var isActive: Bool
    public var createdAt: Date?
    public var updatedAt: Date?

    public init(
        id: UUID? = nil,
        brandCode: String,
        brandName: String,
        description: String,
        isActive: Bool,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.brandCode = brandCode
        self.brandName = brandName
        self.description = description
        self.isActive = isActive
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public init(from uiModel: BrandUIModelProtocol) {
        self.id = nil
        self.brandCode = uiModel.brandCode
        self.brandName = uiModel.brandName
        self.description = uiModel.description
        self.isActive = uiModel.isActive
        self.createdAt = nil
        self.updatedAt = nil
    }
}