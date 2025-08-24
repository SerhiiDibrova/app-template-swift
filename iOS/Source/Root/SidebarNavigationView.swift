import UIKit

protocol SidebarNavigationViewDelegate: AnyObject {
    func didSelectModule(moduleKey: String)
}

protocol ModuleResolver {
    func resolveController(for moduleKey: String) -> UIViewController?
}

class ThemeManager {
    static let shared = ThemeManager()
    var primaryColor: UIColor { return UIColor.systemBlue }
    var textColor: UIColor { return UIColor.label }
    var mutedTextColor: UIColor { return UIColor.secondaryLabel }
    var backgroundColor: UIColor { return UIColor.systemBackground }
}

struct NavItem {
    let id: String
    let labelKey: String
    let iconName: String
    let moduleKey: String
    let isExpandable: Bool
    var isSelected: Bool
    var children: [NavItem]?
}

struct NavSection {
    let id: String
    let titleKey: String
    let isExpandable: Bool
    var items: [NavItem]
    var isExpanded: Bool
}

class SidebarNavigationView: UIView {

    weak var delegate: SidebarNavigationViewDelegate?
    var moduleResolver: ModuleResolver?

    private let tableView = UITableView(frame: .zero, style: .plain)
    private var sections: [NavSection] = []
    private var sectionHeaderDelegate: SectionHeaderViewDelegate?

    init() {
        super.init(frame: .zero)
        setup()
        buildSections()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
        buildSections()
    }

    private func setup() {
        addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: topAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        tableView.backgroundColor = ThemeManager.shared.backgroundColor
        tableView.separatorStyle = .none
        tableView.dataSource = self
        tableView.delegate = self
        tableView.tableFooterView = UIView()
        tableView.register(SidebarNavCell.self, forCellReuseIdentifier: SidebarNavCell.reuseIdentifier)
        tableView.register(SectionHeaderView.self, forHeaderFooterViewReuseIdentifier: SectionHeaderView.reuseIdentifier)
        tableView.estimatedRowHeight = 44
        tableView.rowHeight = UITableView.automaticDimension
        sectionHeaderDelegate = self
    }

    private func l(_ key: String) -> String {
        NSLocalizedString(key, comment: "")
    }

    private func buildSections() {
        // Dashboard (single interactive row, no separate header to avoid duplication)
        let dashboardItem = NavItem(
            id: "dashboard",
            labelKey: "Dashboard",
            iconName: "icon_dashboard",
            moduleKey: "Dashboard",
            isExpandable: false,
            isSelected: false,
            children: nil
        )
        let dashboardSection = NavSection(
            id: "sec_dashboard",
            titleKey: "Dashboard",
            isExpandable: false,
            items: [dashboardItem],
            isExpanded: true
        )

        // Masters
        let mastersItems = [
            NavItem(id: "mc", labelKey: "Masters.MainCategory", iconName: "icon_maincategory", moduleKey: "MainCategory", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "brand", labelKey: "Masters.Brand", iconName: "icon_brand", moduleKey: "Brand", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "vendor", labelKey: "Masters.Vendor", iconName: "icon_vendor", moduleKey: "Vendor", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "third", labelKey: "Masters.ThirdCategory", iconName: "icon_third", moduleKey: "ThirdCategory", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "second", labelKey: "Masters.SecondCategory", iconName: "icon_second", moduleKey: "SecondCategory", isExpandable: false, isSelected: false, children: nil)
        ]
        let mastersSection = NavSection(
            id: "sec_masters",
            titleKey: "Masters",
            isExpandable: true,
            items: mastersItems,
            isExpanded: true
        )

        // Products
        let productItem = NavItem(id: "addproduct", labelKey: "Products.AddProduct", iconName: "icon_addproduct", moduleKey: "AddProduct", isExpandable: false, isSelected: false, children: nil)
        let productsSection = NavSection(
            id: "sec_products",
            titleKey: "Products",
            isExpandable: true,
            items: [productItem],
            isExpanded: true
        )

        // Orders
        let ordersItems = [
            NavItem(id: "makemade", labelKey: "Orders.MakeSale", iconName: "icon_makesale", moduleKey: "MakeSale", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "saleshist", labelKey: "Orders.SalesHistory", iconName: "icon_saleshistory", moduleKey: "SalesHistory", isExpandable: false, isSelected: false, children: nil),
            NavItem(id: "invoicereport", labelKey: "Orders.InvoiceReport", iconName: "icon_invoicereport", moduleKey: "InvoiceReport", isExpandable: false, isSelected: false, children: nil)
        ]
        let ordersSection = NavSection(
            id: "sec_orders",
            titleKey: "Orders",
            isExpandable: true,
            items: ordersItems,
            isExpanded: true
        )

        // Expense
        let expenseItem = NavItem(id: "expense", labelKey: "Expense", iconName: "icon_expense", moduleKey: "Expense", isExpandable: false, isSelected: false, children: nil)
        let expenseSection = NavSection(
            id: "sec_expense",
            titleKey: "Expense",
            isExpandable: false,
            items: [expenseItem],
            isExpanded: true
        )

        // Users
        let usersItem = NavItem(id: "users", labelKey: "Users", iconName: "icon_users", moduleKey: "Users", isExpandable: false, isSelected: false, children: nil)
        let usersSection = NavSection(
            id: "sec_users",
            titleKey: "Users",
            isExpandable: false,
            items: [usersItem],
            isExpanded: true
        )

        // BarCode
        let barcodeItem = NavItem(id: "barcode", labelKey: "BarCode", iconName: "icon_barcode", moduleKey: "BarCode", isExpandable: false, isSelected: false, children: nil)
        let barcodeSection = NavSection(
            id: "sec_barcode",
            titleKey: "BarCode",
            isExpandable: false,
            items: [barcodeItem],
            isExpanded: true
        )

        // Settings
        let settingsItem = NavItem(id: "settings", labelKey: "Settings", iconName: "icon_settings", moduleKey: "Settings", isExpandable: false, isSelected: false, children: nil)
        let settingsSection = NavSection(
            id: "sec_settings",
            titleKey: "Settings",
            isExpandable: false,
            items: [settingsItem],
            isExpanded: true
        )

        sections = [dashboardSection, mastersSection, productsSection, ordersSection, expenseSection, usersSection, barcodeSection, settingsSection]
        // Ensure initial selection none
        clearAllSelections()
    }

    private func indexPathFor(moduleKey: String) -> (section: Int, row: Int)? {
        for (sIndex, section) in sections.enumerated() {
            for (iIndex, item) in section.items.enumerated() {
                if item.moduleKey == moduleKey {
                    return (sIndex, iIndex)
                }
            }
        }
        return nil
    }

    private func updateSelection(for moduleKey: String) {
        var updated = false
        for sIndex in sections.indices {
            for iIndex in sections[sIndex].items.indices {
                var item = sections[sIndex].items[iIndex]
                let shouldBeSelected = (item.moduleKey == moduleKey)
                if item.isSelected != shouldBeSelected {
                    item.isSelected = shouldBeSelected
                    sections[sIndex].items[iIndex] = item
                    updated = true
                }
            }
        }
        if updated {
            tableView.reloadData()
        }
    }

    public func selectModule(moduleKey: String) {
        if let _ = indexPathFor(moduleKey: moduleKey) {
            updateSelection(for: moduleKey)
        } else {
            // Unknown moduleKey, ignore
        }
    }

    private func clearAllSelections() {
        for sIndex in sections.indices {
            for iIndex in sections[sIndex].items.indices {
                var it = sections[sIndex].items[iIndex]
                it.isSelected = false
                sections[sIndex].items[iIndex] = it
            }
        }
        tableView.reloadData()
    }
}

extension SidebarNavigationView: UITableViewDataSource, UITableViewDelegate {

    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        var s = sections[section]
        if s.isExpandable && !s.isExpanded {
            return 0
        }
        return s.items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        guard let cell = tableView.dequeueReusableCell(withIdentifier: SidebarNavCell.reuseIdentifier, for: indexPath) as? SidebarNavCell else {
            return UITableViewCell()
        }

        let section = sections[indexPath.section]
        let item = section.items[indexPath.row]
        let isSelected = item.isSelected

        cell.configure(with: item, isSelected: isSelected, theme: ThemeManager.shared)

        // Accessibility
        cell.accessibilityLabel = l(item.labelKey)
        cell.accessibilityTraits = isSelected ? [.button, .selected] : .button

        return cell
    }

    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        // Do not show header for the Dashboard section to avoid duplication
        if section == 0 {
            return nil
        }
        guard let header = tableView.dequeueReusableHeaderFooterView(withIdentifier: SectionHeaderView.reuseIdentifier) as? SectionHeaderView else {
            return nil
        }
        let sec = sections[section]
        header.configure(
            title: l(sec.titleKey),
            isExpandable: sec.isExpandable,
            isExpanded: sec.isExpanded,
            section: section
        )
        header.delegate = sectionHeaderDelegate
        return header
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // Dashboard (section 0) should have no header
        if section == 0 {
            return 0.0
        }
        return 44.0
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        var section = sections[indexPath.section]
        var item = section.items[indexPath.row]

        // Update selection state: only one selected
        for sIndex in sections.indices {
            for iIndex in sections[sIndex].items.indices {
                var it = sections[sIndex].items[iIndex]
                it.isSelected = (sIndex == indexPath.section && iIndex == indexPath.row)
                sections[sIndex].items[iIndex] = it
            }
        }

        tableView.reloadData()

        delegate?.didSelectModule(moduleKey: item.moduleKey)
    }
}

extension SidebarNavigationView: SectionHeaderViewDelegate {
    func didTapSection(_ sectionIndex: Int) {
        guard sections.indices.contains(sectionIndex) else { return }
        var sec = sections[sectionIndex]
        if sec.isExpandable {
            sec.isExpanded.toggle()
            sections[sectionIndex] = sec
            // Animate row changes
            tableView.reloadSections(IndexSet(integer: sectionIndex), with: .automatic)
        }
    }
}

// MARK: - UI Components

class SidebarNavCell: UITableViewCell {

    static let reuseIdentifier = "SidebarNavCell"

    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let leftIndicatorView = UIView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        selectionStyle = .none
        contentView.backgroundColor = UIColor.clear

        leftIndicatorView.translatesAutoresizingMaskIntoConstraints = false
        leftIndicatorView.backgroundColor = UIColor.systemBlue
        leftIndicatorView.isHidden = true
        contentView.addSubview(leftIndicatorView)

        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = UIColor.systemGray
        contentView.addSubview(iconImageView)

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
        titleLabel.textColor = UIColor.label
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            leftIndicatorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            leftIndicatorView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            leftIndicatorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            leftIndicatorView.widthAnchor.constraint(equalToConstant: 4),

            iconImageView.leadingAnchor.constraint(equalTo: leftIndicatorView.trailingAnchor, constant: 12),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),

            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -12)
        ])
    }

    func configure(with item: NavItem, isSelected: Bool, theme: ThemeManager) {
        let image = UIImage(named: item.iconName)?.withRenderingMode(.alwaysTemplate)
        iconImageView.image = image
        iconImageView.tintColor = isSelected ? UIColor.white : theme.mutedTextColor

        titleLabel.text = NSLocalizedString(item.labelKey, comment: "")
        titleLabel.textColor = isSelected ? UIColor.white : theme.mutedTextColor

        if isSelected {
            contentView.backgroundColor = theme.primaryColor
            titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .bold)
            leftIndicatorView.isHidden = false
        } else {
            contentView.backgroundColor = UIColor.clear
            titleLabel.font = UIFont.systemFont(ofSize: 15, weight: .regular)
            leftIndicatorView.isHidden = true
        }
        // Accessibility
        accessibilityLabel = titleLabel.text
        iconImageView.accessibilityLabel = titleLabel.text
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        iconImageView.image = nil
        titleLabel.text = nil
        leftIndicatorView.isHidden = true
        contentView.backgroundColor = UIColor.clear
        titleLabel.textColor = UIColor.label
    }
}

protocol SectionHeaderViewDelegate: AnyObject {
    func didTapSection(_ sectionIndex: Int)
}

class SectionHeaderView: UITableViewHeaderFooterView {

    static let reuseIdentifier = "SectionHeaderView"

    weak var delegate: SectionHeaderViewDelegate?
    private var sectionIndex: Int = 0
    private let titleLabel = UILabel()
    private let chevronImageView = UIImageView()
    private let tapGesture = UITapGestureRecognizer()

    override init(reuseIdentifier: String?) {
        super.init(reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }

    private func setupUI() {
        contentView.backgroundColor = UIColor.clear

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = UIFont.systemFont(ofSize: 12, weight: .semibold)
        titleLabel.textColor = UIColor.secondaryLabel
        contentView.addSubview(titleLabel)

        chevronImageView.translatesAutoresizingMaskIntoConstraints = false
        chevronImageView.contentMode = .scaleAspectFit
        chevronImageView.image = UIImage(systemName: "chevron.right")
        chevronImageView.tintColor = UIColor.secondaryLabel
        contentView.addSubview(chevronImageView)

        tapGesture.addTarget(self, action: #selector(handleTap))
        addGestureRecognizer(tapGesture)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            chevronImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            chevronImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            chevronImageView.widthAnchor.constraint(equalToConstant: 12),
            chevronImageView.heightAnchor.constraint(equalToConstant: 12)
        ])
    }

    func configure(title: String, isExpandable: Bool, isExpanded: Bool, section: Int) {
        self.sectionIndex = section
        titleLabel.text = title

        if isExpandable {
            chevronImageView.isHidden = false
            let rotationAngle: CGFloat = isExpanded ? .pi / 2 : 0
            UIView.animate(withDuration: 0.15) {
                self.chevronImageView.transform = CGAffineTransform(rotationAngle: rotationAngle)
            }
        } else {
            chevronImageView.isHidden = true
        }
    }

    @objc private func handleTap() {
        delegate?.didTapSection(sectionIndex)
    }
}