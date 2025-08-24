import Foundation

public struct MainCategoryUIModel: Codable, Identifiable {
    public var id: String?
    public var name: String
    public var code: String
    public var description: String?
    public var isActive: Bool
    public var createdDate: Date?
    public var modifiedDate: Date?

    public var createdDateText: String {
        guard let date = createdDate else { return "" }
        return Self.dateFormatter.string(from: date)
    }

    public var modifiedDateText: String {
        guard let date = modifiedDate else { return "" }
        return Self.dateFormatter.string(from: date)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale.current
        return formatter
    }()

    public init(id: String? = nil, name: String, code: String, description: String? = nil, isActive: Bool = true, createdDate: Date? = nil, modifiedDate: Date? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.description = description
        self.isActive = isActive
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}