package FormAddProductViewModel
import Foundation

struct FormAddProductColumnDefinition {
    let key: String
    var title: String
    var isVisible: Bool
}

private struct ConfigColumn: Decodable {
    let key: String
    let title: String?
    let isVisible: Bool?
}
private struct Config: Decodable {
    let columns: [ConfigColumn]
}

struct Product {
    var name: String
    var sku: String
    var price: String
    var quantity: String
    var description: String
    var category: String
    var brand: String
    var weight: String
    var dimensions: String
    var color: String
    var material: String
    var supplier: String
    var warehouse: String
    var notes: String

    static func defaultProduct() -> Product {
        return Product(name: "", sku: "", price: "", quantity: "", description: "", category: "", brand: "", weight: "", dimensions: "", color: "", material: "", supplier: "", warehouse: "", notes: "")
    }
}

final class FormAddProductViewModel {
    private(set) var columns: [FormAddProductColumnDefinition] = []
    private(set) var currentProduct: Product = Product.defaultProduct()

    var persistCallback: ((Product) -> Void)?

    private let defaultKeys: [String] = [
        "name",
        "sku",
        "price",
        "quantity",
        "description",
        "category",
        "brand",
        "weight",
        "dimensions",
        "color",
        "material",
        "supplier",
        "warehouse",
        "notes"
    ]

    init(product: Product? = nil) {
        if let p = product {
            self.currentProduct = p
        } else {
            self.currentProduct = Product.defaultProduct()
        }
        self.columns = initializeWithDefaults()
    }

    private func initializeWithDefaults() -> [FormAddProductColumnDefinition] {
        return defaultKeys.map { key in
            FormAddProductColumnDefinition(key: key, title: localizedHeader(forKey: key), isVisible: true)
        }
    }

    func loadInitialColumnDefinitions(fromConfig url: URL) -> [FormAddProductColumnDefinition] {
        guard let data = try? Data(contentsOf: url) else {
            self.columns = initializeWithDefaults()
            return self.columns
        }
        let loaded = loadInitialColumnDefinitions(fromData: data)
        self.columns = loaded
        return loaded
    }

    func loadInitialColumnDefinitions(fromData data: Data) -> [FormAddProductColumnDefinition] {
        var cols: [FormAddProductColumnDefinition] = []

        if let cfg = try? JSONDecoder().decode(Config.self, from: data) {
            var seen = Set<String>()
            for c in cfg.columns {
                let key = c.key
                if seen.contains(key) { continue }
                seen.insert(key)
                let title = c.title ?? localizedHeader(forKey: key)
                let visible = c.isVisible ?? true
                cols.append(FormAddProductColumnDefinition(key: key, title: title, isVisible: visible))
            }
        }

        let requiredKeys = defaultKeys
        var existingMap: [String: FormAddProductColumnDefinition] = [:]
        for col in cols { existingMap[col.key] = col }

        var ordered: [FormAddProductColumnDefinition] = []
        for key in requiredKeys {
            if let existing = existingMap[key] {
                ordered.append(existing)
            } else {
                ordered.append(FormAddProductColumnDefinition(key: key, title: localizedHeader(forKey: key), isVisible: true))
            }
        }

        return ordered
    }

    func updateProductFromUI(_ uiState: [String: String]) -> Product {
        var p = currentProduct
        for (key, value) in uiState {
            switch key {
            case "name": p.name = value
            case "sku": p.sku = value
            case "price": p.price = value
            case "quantity": p.quantity = value
            case "description": p.description = value
            case "category": p.category = value
            case "brand": p.brand = value
            case "weight": p.weight = value
            case "dimensions": p.dimensions = value
            case "color": p.color = value
            case "material": p.material = value
            case "supplier": p.supplier = value
            case "warehouse": p.warehouse = value
            case "notes": p.notes = value
            default: break
            }
        }
        currentProduct = p
        return p
    }

    func mapProductToUI() -> [String: String] {
        let p = currentProduct
        return [
            "name": p.name,
            "sku": p.sku,
            "price": p.price,
            "quantity": p.quantity,
            "description": p.description,
            "category": p.category,
            "brand": p.brand,
            "weight": p.weight,
            "dimensions": p.dimensions,
            "color": p.color,
            "material": p.material,
            "supplier": p.supplier,
            "warehouse": p.warehouse,
            "notes": p.notes
        ]
    }

    func saveProduct() -> Product {
        if currentProduct.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            currentProduct.name = "Untitled"
        }
        persistCallback?(currentProduct)
        return currentProduct
    }

    private func localizedHeader(forKey key: String) -> String {
        return NSLocalizedString(key, comment: "")
    }
}