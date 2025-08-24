import Foundation

public protocol CategoryDataSource {
    func getSecondCategories() -> [String]
    func getThirdCategories() -> [String]
}

public class MockCategoryDataSource: CategoryDataSource {
    public init() {}

    public func getSecondCategories() -> [String] {
        return ["Electronics", "Home & Kitchen", "Fashion", "Sports"]
    }

    public func getThirdCategories() -> [String] {
        return ["Accessories", "Tools", "Gadgets"]
    }
}

public protocol CategoryRepository {
    func LoadSecondCategories() -> [String]
    func LoadThirdCategories() -> [String]
}

public class CategoryRepositoryImpl: CategoryRepository {
    private let dataSource: CategoryDataSource
    private let notSelected = "Not Selected"

    public init(dataSource: CategoryDataSource = MockCategoryDataSource()) {
        self.dataSource = dataSource
    }

    public func LoadSecondCategories() -> [String] {
        var categories = dataSource.getSecondCategories()
        categories.insert(notSelected, at: 0)
        return categories
    }

    public func LoadThirdCategories() -> [String] {
        var categories = dataSource.getThirdCategories()
        categories.insert(notSelected, at: 0)
        return categories
    }
}