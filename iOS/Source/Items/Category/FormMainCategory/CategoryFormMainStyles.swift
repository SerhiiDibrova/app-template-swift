import UIKit

public enum CategoryFormMainStyles {

    public struct Colors {
        public static let background = UIColor.systemBackground
        public static let surface = UIColor.secondarySystemBackground
        public static let text = UIColor.label
        public static let secondaryText = UIColor.secondaryLabel
        public static let border = UIColor.separator
        public static let accent = UIColor.systemBlue
        public static let positive = UIColor.systemGreen
        public static let negative = UIColor.systemRed
        public static let placeholder = UIColor.placeholderText
    }

    public struct Typography {
        public static var title: UIFont { UIFont.preferredFont(forTextStyle: .title1) }
        public static var headline: UIFont { UIFont.preferredFont(forTextStyle: .headline) }
        public static var subhead: UIFont { UIFont.preferredFont(forTextStyle: .subheadline) }
        public static var body: UIFont { UIFont.preferredFont(forTextStyle: .body) }
        public static var caption: UIFont { UIFont.preferredFont(forTextStyle: .caption1) }
    }

    public struct Spacing {
        public static let xSmall: CGFloat = 6
        public static let small: CGFloat = 8
        public static let medium: CGFloat = 12
        public static let large: CGFloat = 16
        public static let xLarge: CGFloat = 24
        public static let cornerRadius: CGFloat = 10
    }

    public struct CellStyle {
        public static func apply(to cell: UITableViewCell) {
            cell.backgroundColor = CategoryFormMainStyles.Colors.surface
            cell.contentView.backgroundColor = CategoryFormMainStyles.Colors.surface
            cell.textLabel?.font = CategoryFormMainStyles.Typography.body
            cell.textLabel?.textColor = CategoryFormMainStyles.Colors.text
            cell.selectionStyle = .default
            cell.contentView.layer.cornerRadius = CategoryFormMainStyles.Spacing.cornerRadius
            cell.contentView.layer.masksToBounds = true
        }
    }

    public struct HeaderStyle {
        public static func style(_ header: UITableViewHeaderFooterView) {
            header.contentView.backgroundColor = CategoryFormMainStyles.Colors.surface
            header.textLabel?.font = CategoryFormMainStyles.Typography.subhead
            header.textLabel?.textColor = CategoryFormMainStyles.Colors.secondaryText
            header.contentView.layer.borderWidth = 0.5
            header.contentView.layer.borderColor = CategoryFormMainStyles.Colors.border.cgColor
        }
    }

    public struct Table {
        public static func applyDefaultAppearance(to tableView: UITableView) {
            tableView.backgroundColor = CategoryFormMainStyles.Colors.background
            tableView.separatorColor = CategoryFormMainStyles.Colors.border
            tableView.separatorInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
            tableView.rowHeight = UITableView.automaticDimension
            tableView.estimatedRowHeight = 44
        }

        public static func registerDefaultCells(for tableView: UITableView) {
            tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CategoryFormMainCell")
        }

        public static func styleFooterLabel(_ label: UILabel) {
            label.font = CategoryFormMainStyles.Typography.caption
            label.textColor = CategoryFormMainStyles.Colors.secondaryText
        }
    }

}

public extension UITableViewCell {
    func applyCategoryFormMainStyle() {
        CategoryFormMainStyles.CellStyle.apply(to: self)
    }
}

public extension UITableViewHeaderFooterView {
    func applyCategoryFormMainHeaderStyle() {
        CategoryFormMainStyles.HeaderStyle.style(self)
    }
}

public extension UILabel {
    func applyCategoryFormMainBodyStyle() {
        self.font = CategoryFormMainStyles.Typography.body
        self.textColor = CategoryFormMainStyles.Colors.text
    }
}