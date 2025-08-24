package com.example.mapper
import Foundation

struct MasterCategory {
    let id: String
    var name: String
    var description: String?
}

struct Vendor {
    let id: String
    var name: String
    var contactEmail: String?
}

struct Product {
    let id: String
    var name: String
    var price: Double
    var currencyCode: String
    var category: MasterCategory
    var vendor: Vendor
    let createdAt: Date
}

struct User {
    let id: String
    var username: String
    var fullName: String
    var email: String?
}

struct Order {
    let id: String
    var user: User
    var products: [Product]
    var totalAmount: Double
    var currencyCode: String
    let createdAt: Date
    var status: String
}

struct KPIViewModel {
    let totalRevenue: Double
    let totalOrders: Int
    let topProductName: String
}

struct ProductCreateUI {
    let name: String
    let priceText: String
    let categoryId: String
    let vendorId: String
}

struct ProductUpdateUI {
    let id: String
    let name: String
    let priceText: String
    let categoryId: String
    let vendorId: String
}

struct ProductUI {
    let id: String
    let name: String
    let priceText: String
    let categoryName: String
    let vendorName: String
    let createdAtText: String
}

struct MasterCategoryCreateUI {
    let name: String
    let description: String?
}

struct MasterCategoryUI {
    let id: String
    let name: String
    let description: String?
}

struct VendorCreateUI {
    let name: String
    let contactEmail: String?
}

struct VendorUI {
    let id: String
    let name: String
    let contactEmail: String?
}

struct UserUI {
    let id: String
    let username: String
    let displayName: String
}

struct OrderUI {
    let id: String
    let userDisplayName: String
    let totalAmountText: String
    let createdAtText: String
    let status: String
}

struct KPIUI {
    let totalRevenueText: String
    let totalOrders: Int
    let topProductName: String
}

final class FillEntityMapper {
    private static func localizedLabel(forKey key: String) -> String {
        let lang = Locale.current.languageCode ?? "en"
        let esDict: [String: String] = [
            "price": "Precio",
            "createdAt": "Creado En",
            "vendor": "Proveedor",
            "category": "Categoría",
            "name": "Nombre",
            "description": "Descripción",
            "totalRevenue": "Ingresos Totales",
            "orders": "Pedidos",
            "topProduct": "Producto Superior"
        ]
        if lang == "es" {
            return esDict[key] ?? key
        }
        let enDict: [String: String] = [
            "price": "Price",
            "createdAt": "Created At",
            "vendor": "Vendor",
            "category": "Category",
            "name": "Name",
            "description": "Description",
            "totalRevenue": "Total Revenue",
            "orders": "Orders",
            "topProduct": "Top Product"
        ]
        return enDict[key] ?? key
    }

    static func formatCurrency(_ amount: Double, currencyCode: String) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.locale = Locale.current
        nf.currencyCode = currencyCode
        if let s = nf.string(from: NSNumber(value: amount)) {
            return s
        } else {
            return "\(amount) \(currencyCode)"
        }
    }

    static func formatDate(_ date: Date) -> String {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .none
        df.locale = Locale.current
        return df.string(from: date)
    }

    private static func parsePriceText(_ text: String) -> Double? {
        let locale = Locale.current
        let nf = NumberFormatter()
        nf.locale = locale
        nf.numberStyle = .decimal
        if let num = nf.number(from: text) {
            return num.doubleValue
        }
        let cleaned = text.filter { ch in
            if ch.isNumber { return true }
            return ch == "." || ch == "," || ch == "-" || ch == " "
        }.trimmingCharacters(in: .whitespacesAndNewlines)

        if let num2 = nf.number(from: cleaned) {
            return num2.doubleValue
        }
        let alt = cleaned.replacingOccurrences(of: ",", with: ".")
        if let num3 = nf.number(from: alt) {
            return num3.doubleValue
        }
        return nil
    }

    static func mapCreateProduct(ui: ProductCreateUI, category: MasterCategory, vendor: Vendor, currencyCode: String, idProvider: () -> String, createdAtProvider: () -> Date) -> Result<Product, Error> {
        let name = ui.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .failure(MappingError.missingName) }
        guard let price = parsePriceText(ui.priceText) else { return .failure(MappingError.invalidPrice) }
        let id = idProvider()
        let createdAt = createdAtProvider()
        let product = Product(id: id, name: name, price: price, currencyCode: currencyCode, category: category, vendor: vendor, createdAt: createdAt)
        return .success(product)
    }

    static func mapUpdateProduct(ui: ProductUpdateUI, existing: Product, category: MasterCategory, vendor: Vendor) -> Result<Product, Error> {
        let name = ui.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return .failure(MappingError.missingName) }
        guard let price = parsePriceText(ui.priceText) else { return .failure(MappingError.invalidPrice) }
        var updated = existing
        updated.name = name
        updated.price = price
        updated.category = category
        updated.vendor = vendor
        return .success(updated)
    }

    static func mapProductToUI(_ product: Product) -> ProductUI {
        let priceText = formatCurrency(product.price, currencyCode: product.currencyCode)
        let createdAtText = formatDate(product.createdAt)
        return ProductUI(
            id: product.id,
            name: product.name,
            priceText: priceText,
            categoryName: product.category.name,
            vendorName: product.vendor.name,
            createdAtText: createdAtText
        )
    }

    static func mapCreateMasterCategory(ui: MasterCategoryCreateUI, idProvider: () -> String) -> MasterCategory {
        return MasterCategory(id: idProvider(), name: ui.name, description: ui.description)
    }

    static func mapMasterCategoryToUI(_ category: MasterCategory) -> MasterCategoryUI {
        return MasterCategoryUI(id: category.id, name: category.name, description: category.description)
    }

    static func mapCreateVendor(ui: VendorCreateUI, idProvider: () -> String) -> Vendor {
        return Vendor(id: idProvider(), name: ui.name, contactEmail: ui.contactEmail)
    }

    static func mapVendorToUI(_ vendor: Vendor) -> VendorUI {
        return VendorUI(id: vendor.id, name: vendor.name, contactEmail: vendor.contactEmail)
    }

    static func mapUserToUI(_ user: User) -> UserUI {
        return UserUI(id: user.id, username: user.username, displayName: user.fullName)
    }

    static func mapOrderToUI(_ order: Order) -> OrderUI {
        let userDisplay = order.user.displayName
        let totalText = formatCurrency(order.totalAmount, currencyCode: order.currencyCode)
        let createdText = formatDate(order.createdAt)
        return OrderUI(
            id: order.id,
            userDisplayName: userDisplay,
            totalAmountText: totalText,
            createdAtText: createdText,
            status: order.status
        )
    }

    static func mapKPIToUI(_ kpi: KPIViewModel) -> KPIUI {
        let revenueText = formatCurrency(kpi.totalRevenue, currencyCode: Locale.current.currencyCode ?? "USD")
        return KPIUI(totalRevenueText: revenueText, totalOrders: kpi.totalOrders, topProductName: kpi.topProductName)
    }

    enum MappingError: Error {
        case missingName
        case invalidPrice
    }

    static func localeCurrencyCode() -> String {
        return Locale.current.currencyCode ?? "USD"
    }
}