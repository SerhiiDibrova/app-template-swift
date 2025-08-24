import Foundation

struct MainCategory: Codable, Equatable, Hashable {
    var id: Int64?
    var name: String
    var code: String?
    var description: String?
    var isActive: Bool
    var createdDate: Date?
    var modifiedDate: Date?

    init(id: Int64? = nil,
         name: String,
         code: String? = nil,
         description: String? = nil,
         isActive: Bool = true,
         createdDate: Date? = nil,
         modifiedDate: Date? = nil) {
        self.id = id
        self.name = name
        self.code = code
        self.description = description
        self.isActive = isActive
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}