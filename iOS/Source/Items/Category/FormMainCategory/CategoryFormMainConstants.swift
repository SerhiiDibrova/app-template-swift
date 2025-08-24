import Foundation

public struct CategoryFormMainConstants {
    public struct CellIdentifiers {
        public static let categoryCell = "CategoryFormMainCategoryCell"
        public static let categoryHeaderCell = "CategoryFormMainCategoryHeaderCell"
        public static let emptyStateCell = "CategoryFormMainEmptyStateCell"
    }

    public struct NotificationNames {
        public static let categoryListChanged = Notification.Name("CategoryFormMain.categoryListChanged")
        public static let categoryChanged = Notification.Name("CategoryFormMain.categoryChanged")
    }

    public struct Segues {
        public static let showCategoryDetail = "CategoryFormMain.showCategoryDetail"
        public static let addCategory = "CategoryFormMain.addCategory"
        public static let editCategory = "CategoryFormMain.editCategory"
    }
}