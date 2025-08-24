import Foundation

public struct MasterCategoryUI {
    public let id: String
    public let title: String
    public let groupTitle: String?
    public let colorHex: String?
}

public struct MasterGroup {
    public var id: String
    public var title: String
    public var colorHex: String?
    public var createdAt: Date
    public var updatedAt: Date
}

public struct MasterCategory {
    public var id: String
    public var title: String
    public var groupId: String?
    public var colorHex: String?
    public var createdAt: Date
    public var updatedAt: Date
}

public final class FillEntityMapper {
    public static func toUI(category: MasterCategory, groups: [String: MasterGroup]) -> MasterCategoryUI {
        let groupTitle = category.groupId.flatMap { groups[$0]?.title }
        return MasterCategoryUI(id: category.id, title: category.title, groupTitle: groupTitle, colorHex: category.colorHex)
    }
}

public protocol MasterCategoriesRepoProtocol {
    func fetchAllCategories() -> [MasterCategory]
    func fetchAllGroups() -> [MasterGroup]
    func fetchCategory(byId id: String) -> MasterCategory?
    func fetchGroup(byId id: String) -> MasterGroup?
    func createCategory(_ category: MasterCategory) -> MasterCategory
    func updateCategory(_ category: MasterCategory) -> MasterCategory?
    func deleteCategory(withId id: String) -> Bool
    func createGroup(_ group: MasterGroup) -> MasterGroup
    func updateGroup(_ group: MasterGroup) -> MasterGroup?
    func deleteGroup(withId id: String) -> Bool
}

public final class InMemoryMasterCategoriesRepo: MasterCategoriesRepoProtocol {
    private var categories: [String: MasterCategory] = [:]
    private var groups: [String: MasterGroup] = [:]

    public init() {
        seedData()
    }

    private func seedData() {
        let now = Date()

        // Seed KPI demo groups
        let gSales = MasterGroup(
            id: "grp_sales",
            title: "Sales KPIs",
            colorHex: "#FF5733",
            createdAt: now,
            updatedAt: now
        )

        let gCustomer = MasterGroup(
            id: "grp_customer",
            title: "Customer KPIs",
            colorHex: "#33C1FF",
            createdAt: now,
            updatedAt: now
        )

        let gFinance = MasterGroup(
            id: "grp_finance",
            title: "Finance KPIs",
            colorHex: "#8D33FF",
            createdAt: now,
            updatedAt: now
        )

        groups[gSales.id] = gSales
        groups[gCustomer.id] = gCustomer
        groups[gFinance.id] = gFinance

        // Seed KPI demo categories (including nested/grouped scenarios)
        let cRevenue = MasterCategory(
            id: "cat_revenue",
            title: "Total Revenue",
            groupId: gSales.id,
            colorHex: "#FF0000",
            createdAt: now,
            updatedAt: now
        )

        let cOrders = MasterCategory(
            id: "cat_orders",
            title: "Orders Count",
            groupId: gSales.id,
            colorHex: "#00FF00",
            createdAt: now,
            updatedAt: now
        )

        let cNPS = MasterCategory(
            id: "cat_nps",
            title: "Net Promoter Score",
            groupId: gCustomer.id,
            colorHex: nil,
            createdAt: now,
            updatedAt: now
        )

        let cCAC = MasterCategory(
            id: "cat_cac",
            title: "Customer Acquisition Cost",
            groupId: gFinance.id,
            colorHex: "#0000FF",
            createdAt: now,
            updatedAt: now
        )

        let cRenewal = MasterCategory(
            id: "cat_renewal",
            title: "Renewal Rate",
            groupId: gCustomer.id,
            colorHex: nil,
            createdAt: now,
            updatedAt: now
        )

        categories[cRevenue.id] = cRevenue
        categories[cOrders.id] = cOrders
        categories[cNPS.id] = cNPS
        categories[cCAC.id] = cCAC
        categories[cRenewal.id] = cRenewal
    }

    public func fetchAllCategories() -> [MasterCategory] {
        Array(categories.values)
    }

    public func fetchAllGroups() -> [MasterGroup] {
        Array(groups.values)
    }

    public func fetchCategory(byId id: String) -> MasterCategory? {
        categories[id]
    }

    public func fetchGroup(byId id: String) -> MasterGroup? {
        groups[id]
    }

    public func createCategory(_ category: MasterCategory) -> MasterCategory {
        var c = category
        if c.id.isEmpty {
            c.id = UUID().uuidString
        }
        // Validate referenced groupId exists; if not, drop the reference to ensure referential integrity
        if let gid = c.groupId, groups[gid] == nil {
            c.groupId = nil
        }
        let now = Date()
        c.createdAt = now
        c.updatedAt = now
        categories[c.id] = c
        return c
    }

    public func updateCategory(_ category: MasterCategory) -> MasterCategory? {
        guard categories[category.id] != nil else { return nil }
        var updated = category
        // Validate updated groupId exists; if not, drop the reference
        if let gid = updated.groupId, groups[gid] == nil {
            updated.groupId = nil
        }
        updated.updatedAt = Date()
        categories[updated.id] = updated
        return updated
    }

    public func deleteCategory(withId id: String) -> Bool {
        if categories.removeValue(forKey: id) != nil {
            return true
        }
        return false
    }

    public func createGroup(_ group: MasterGroup) -> MasterGroup {
        var g = group
        if g.id.isEmpty {
            g.id = UUID().uuidString
        }
        let now = Date()
        g.createdAt = now
        g.updatedAt = now
        groups[g.id] = g
        return g
    }

    public func updateGroup(_ group: MasterGroup) -> MasterGroup? {
        guard groups[group.id] != nil else { return nil }
        var updated = group
        updated.updatedAt = Date()
        groups[updated.id] = updated
        return updated
    }

    public func deleteGroup(withId id: String) -> Bool {
        if groups.removeValue(forKey: id) != nil {
            // Remove references to this group from categories
            let affectedKeys = categories.filter { $0.value.groupId == id }.map { $0.key }
            for key in affectedKeys {
                if var cat = categories[key] {
                    cat.groupId = nil
                    cat.updatedAt = Date()
                    categories[key] = cat
                }
            }
            return true
        }
        return false
    }
}