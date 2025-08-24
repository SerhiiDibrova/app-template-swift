import Foundation

final class MainCategory {
    var id: UUID
    var name: String
    var createdDate: Date
    var modifiedDate: Date?

    init(id: UUID, name: String, createdDate: Date, modifiedDate: Date? = nil) {
        self.id = id
        self.name = name
        self.createdDate = createdDate
        self.modifiedDate = modifiedDate
    }
}

struct MainCategoryUIModel {
    var id: String
    var name: String
    var created: String
    var modified: String?
}

struct DateFormatterHelper {
    private static let formatter: DateFormatter = {
        let df = DateFormatter()
        df.locale = Locale.current
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()

    static func string(from date: Date) -> String {
        return formatter.string(from: date)
    }

    static func date(from string: String) -> Date? {
        return formatter.date(from: string)
    }
}

final class MainCategoryMapper {
    func toUIModel(domain: MainCategory) -> MainCategoryUIModel {
        let createdString = DateFormatterHelper.string(from: domain.createdDate)
        let modifiedString = domain.modifiedDate != nil ? DateFormatterHelper.string(from: domain.modifiedDate!) : nil
        return MainCategoryUIModel(
            id: domain.id.uuidString,
            name: domain.name,
            created: createdString,
            modified: modifiedString
        )
    }

    func toDomain(uiModel: MainCategoryUIModel) -> MainCategory? {
        guard let uuid = UUID(uuidString: uiModel.id),
              let createdDate = DateFormatterHelper.date(from: uiModel.created)
        else {
            return nil
        }

        let modifiedDate = uiModel.modified != nil ? DateFormatterHelper.date(from: uiModel.modified!) : nil

        return MainCategory(
            id: uuid,
            name: uiModel.name,
            createdDate: createdDate,
            modifiedDate: modifiedDate
        )
    }

    func apply(uiModel: MainCategoryUIModel, to domain: inout MainCategory) {
        domain.name = uiModel.name

        if let modifiedString = uiModel.modified, let modDate = DateFormatterHelper.date(from: modifiedString) {
            domain.modifiedDate = modDate
        }
    }
}