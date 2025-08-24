import UIKit

enum BrandManagementConstants {
    enum PanelLayout {
        case splitViewOnIpad
        case singlePaneOnPhone
        case compact
    }

    static let defaultPanelLayout: PanelLayout = .splitViewOnIpad
    static let defaultIsActiveForNewEntries: Bool = true

    static let displayDateFormat: String = "MMM d, yyyy"
    static let modalDateFormat: String = "yyyy-MM-dd'T'HH:mm:ssZ"

    static let accessibilityIdentifierBrandListTableView: String = "BrandListTableView"
    static let accessibilityIdentifierBrandDetailView: String = "BrandDetailView"
    static let accessibilityIdentifierBrandCell: String = "BrandCell"

    static let notificationBrandUpdated = Notification.Name("BrandManagementBrandUpdated")

    static let brandPrimaryColor: UIColor = UIColor(named: "BrandPrimaryColor") ?? UIColor.systemBlue
    static let brandSecondaryColor: UIColor = UIColor(named: "BrandSecondaryColor") ?? UIColor.systemGray

    static let brandCellHeight: CGFloat = 60.0
    static let panelSplitRatioOnIpad: CGFloat = 0.35

    static let displayDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = displayDateFormat
        df.locale = Locale(identifier: "en_US_POSIX")
        return df
    }()

    static let modalDateFormatter: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = modalDateFormat
        df.locale = Locale(identifier: "en_US_POSIX")
        return df
    }()
}