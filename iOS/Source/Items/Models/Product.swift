import Foundation

struct Product: Codable {
    var id: String?
    var code: String
    var name: String
    var category: String
    var supplier: String?
    var price: Double
    var cost: Double
    var barcode: String?
    var stock: Int
    var reorderLevel: Int
    var taxRate: Double
    var description: String?

    // Codable conformance with flexible id decoding (accepts numeric or string)
    enum CodingKeys: String, CodingKey {
        case id
        case code
        case name
        case category
        case supplier
        case price
        case cost
        case barcode
        case stock
        case reorderLevel
        case taxRate
        case description
    }

    init() {
        self.id = nil
        self.code = ""
        self.name = ""
        self.category = ""
        self.supplier = nil
        self.price = 0.0
        self.cost = 0.0
        self.barcode = nil
        self.stock = 0
        self.reorderLevel = 0
        self.taxRate = 0.0
        self.description = nil
    }

    init(id: String? = nil,
         code: String,
         name: String,
         category: String,
         supplier: String? = nil,
         price: Double,
         cost: Double,
         barcode: String? = nil,
         stock: Int,
         reorderLevel: Int,
         taxRate: Double,
         description: String? = nil) {
        self.id = id
        self.code = code
        self.name = name
        self.category = category
        self.supplier = supplier
        self.price = price
        self.cost = cost
        self.barcode = barcode
        self.stock = stock
        self.reorderLevel = reorderLevel
        self.taxRate = taxRate
        self.description = description
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        // id can be a string or a number in JSON
        if let idInt = try? container.decode(Int64.self, forKey: .id) {
            self.id = String(idInt)
        } else if let idStr = try? container.decode(String.self, forKey: .id) {
            self.id = idStr
        } else {
            self.id = nil
        }

        self.code = try container.decodeIfPresent(String.self, forKey: .code) ?? ""
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.category = try container.decodeIfPresent(String.self, forKey: .category) ?? ""
        self.supplier = try container.decodeIfPresent(String.self, forKey: .supplier)
        self.price = try container.decodeIfPresent(Double.self, forKey: .price) ?? 0.0
        self.cost = try container.decodeIfPresent(Double.self, forKey: .cost) ?? 0.0
        self.barcode = try container.decodeIfPresent(String.self, forKey: .barcode)
        self.stock = try container.decodeIfPresent(Int.self, forKey: .stock) ?? 0
        self.reorderLevel = try container.decodeIfPresent(Int.self, forKey: .reorderLevel) ?? 0
        self.taxRate = try container.decodeIfPresent(Double.self, forKey: .taxRate) ?? 0.0
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(id, forKey: .id)
        try container.encode(code, forKey: .code)
        try container.encode(name, forKey: .name)
        try container.encode(category, forKey: .category)
        try container.encodeIfPresent(supplier, forKey: .supplier)
        try container.encode(price, forKey: .price)
        try container.encode(cost, forKey: .cost)
        try container.encodeIfPresent(barcode, forKey: .barcode)
        try container.encode(stock, forKey: .stock)
        try container.encode(reorderLevel, forKey: .reorderLevel)
        try container.encode(taxRate, forKey: .taxRate)
        try container.encodeIfPresent(description, forKey: .description)
    }

    // Display helpers
    var displayCodeName: String {
        if code.isEmpty && name.isEmpty {
            return ""
        }
        if code.isEmpty {
            return name
        }
        if name.isEmpty {
            return code
        }
        return "\(code) - \(name)"
    }

    var displayStock: String {
        "\(stock)"
    }

    private static let currencyFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.locale = Locale.current
        return f
    }()

    var formattedPrice: String {
        Product.currencyFormatter.string(from: NSNumber(value: price)) ?? String(format: "%.2f", price)
    }

    var formattedCost: String {
        Product.currencyFormatter.string(from: NSNumber(value: cost)) ?? String(format: "%.2f", cost)
    }

    var formattedTaxRate: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .percent
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: taxRate)) ?? String(format: "%.2f%%", taxRate * 100)
    }

    // Validation helpers (pure)
    func isCodeValid() -> Bool {
        !code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func isNameValid() -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func isPriceValid() -> Bool {
        price >= 0
    }
}