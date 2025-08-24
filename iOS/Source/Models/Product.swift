import Foundation

public struct Product: Codable, Equatable {
    public var id: String?
    public var name: String
    public var sku: String
    public var barcode: String
    public var productDescription: String?
    public var categoryId: String?
    public var subCategoryId: String?
    public var vendorId: String?
    public var cost: Double
    public var price: Double
    public var quantityOnHand: Int
    public var reorderLevel: Int

    public init(id: String? = nil,
                name: String,
                sku: String,
                barcode: String,
                productDescription: String? = nil,
                categoryId: String? = nil,
                subCategoryId: String? = nil,
                vendorId: String? = nil,
                cost: Double,
                price: Double,
                quantityOnHand: Int,
                reorderLevel: Int) {
        self.id = id
        self.name = name
        self.sku = sku
        self.barcode = barcode
        self.productDescription = productDescription
        self.categoryId = categoryId
        self.subCategoryId = subCategoryId
        self.vendorId = vendorId
        self.cost = cost
        self.price = price
        self.quantityOnHand = quantityOnHand
        self.reorderLevel = reorderLevel
    }

    public init?(dictionary: [String: Any]) {
        guard let name = dictionary["name"] as? String,
              let sku = dictionary["sku"] as? String,
              let barcode = dictionary["barcode"] as? String else { return nil }

        let id = dictionary["id"] as? String
        let productDescription = dictionary["description"] as? String
        let categoryId = (dictionary["categoryId"] as? String) ?? (dictionary["category_id"] as? String)
        let subCategoryId = (dictionary["subCategoryId"] as? String) ?? (dictionary["sub_category_id"] as? String)
        let vendorId = (dictionary["vendorId"] as? String) ?? (dictionary["vendor_id"] as? String)

        func valueDouble(_ v: Any?) -> Double? {
            guard let v = v else { return nil }
            if let d = v as? Double { return d }
            if let i = v as? Int { return Double(i) }
            if let s = v as? String { return Double(s) }
            return nil
        }

        func valueInt(_ v: Any?) -> Int? {
            guard let v = v else { return nil }
            if let i = v as? Int { return i }
            if let d = v as? Double {
                if d.truncatingRemainder(dividingBy: 1) == 0 {
                    return Int(d)
                } else {
                    return nil
                }
            }
            if let s = v as? String {
                return Int(s)
            }
            return nil
        }

        let cost = valueDouble(dictionary["cost"])
        let price = valueDouble(dictionary["price"])
        let quantityOnHand = valueInt(dictionary["quantityOnHand"])
        let reorderLevel = valueInt(dictionary["reorderLevel"])

        guard let costUnwrapped = cost,
              let priceUnwrapped = price,
              let quantityUnwrapped = quantityOnHand,
              let reorderUnwrapped = reorderLevel else {
            return nil
        }

        self.id = id
        self.name = name
        self.sku = sku
        self.barcode = barcode
        self.productDescription = productDescription
        self.categoryId = categoryId
        self.subCategoryId = subCategoryId
        self.vendorId = vendorId
        self.cost = costUnwrapped
        self.price = priceUnwrapped
        self.quantityOnHand = quantityUnwrapped
        self.reorderLevel = reorderUnwrapped
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case sku
        case barcode
        case productDescription = "description"
        case categoryId
        case subCategoryId
        case vendorId
        case cost
        case price
        case quantityOnHand
        case reorderLevel
    }
}