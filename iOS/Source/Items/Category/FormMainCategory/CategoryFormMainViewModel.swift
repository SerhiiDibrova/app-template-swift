// Package: iOS
import Foundation

public struct CategoryUIModel: Equatable {
    public let id: String
    public let title: String
    public let isSelected: Bool

    public init(id: String, title: String, isSelected: Bool) {
        self.id = id
        self.title = title
        self.isSelected = isSelected
    }
}

public struct CategoryFormMainViewModel {
    public let categories: [CategoryUIModel]
    public let isLoading: Bool
    public let errorMessage: String?

    public init(categories: [CategoryUIModel] = [], isLoading: Bool = false, errorMessage: String? = nil) {
        self.categories = categories
        self.isLoading = isLoading
        self.errorMessage = errorMessage
    }

    public static var empty: CategoryFormMainViewModel {
        CategoryFormMainViewModel()
    }

    public func updating(categories: [CategoryUIModel]? = nil, isLoading: Bool? = nil, errorMessage: String? = nil) -> CategoryFormMainViewModel {
        return CategoryFormMainViewModel(
            categories: categories ?? self.categories,
            isLoading: isLoading ?? self.isLoading,
            errorMessage: errorMessage ?? self.errorMessage
        )
    }
}