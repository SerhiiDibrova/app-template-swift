import Foundation

public struct Product {
    public let productId: String
    public let productName: String
    public let productIdTag: String?
    public let brandName: String?
    public let productUnitStock: Int?
    public let productPerUnitPrice: Double?
    public let productDiscountRate: Double?
    public let productMSRP: Double?
    public let secondCategoryName: String?
    public let thirdCategoryName: String?
    public let vendorName: String?

    public init(
        productId: String,
        productName: String,
        productIdTag: String? = nil,
        brandName: String? = nil,
        productUnitStock: Int? = nil,
        productPerUnitPrice: Double? = nil,
        productDiscountRate: Double? = nil,
        productMSRP: Double? = nil,
        secondCategoryName: String? = nil,
        thirdCategoryName: String? = nil,
        vendorName: String? = nil
    ) {
        self.productId = productId
        self.productName = productName
        self.productIdTag = productIdTag
        self.brandName = brandName
        self.productUnitStock = productUnitStock
        self.productPerUnitPrice = productPerUnitPrice
        self.productDiscountRate = productDiscountRate
        self.productMSRP = productMSRP
        self.secondCategoryName = secondCategoryName
        self.thirdCategoryName = thirdCategoryName
        self.vendorName = vendorName
    }
}

public struct ProductFilters {
    public var categoryName: String?
    public var secondCategoryName: String?
    public var thirdCategoryName: String?
    public var brandName: String?
    public var minPrice: Double?
    public var maxPrice: Double?
    public var minStock: Int?
    public var maxStock: Int?
    public var vendorName: String?

    public init(
        categoryName: String? = nil,
        secondCategoryName: String? = nil,
        thirdCategoryName: String? = nil,
        brandName: String? = nil,
        minPrice: Double? = nil,
        maxPrice: Double? = nil,
        minStock: Int? = nil,
        maxStock: Int? = nil,
        vendorName: String? = nil
    ) {
        self.categoryName = categoryName
        self.secondCategoryName = secondCategoryName
        self.thirdCategoryName = thirdCategoryName
        self.brandName = brandName
        self.minPrice = minPrice
        self.maxPrice = maxPrice
        self.minStock = minStock
        self.maxStock = maxStock
        self.vendorName = vendorName
    }
}

public protocol ProductRepository {
    func getAll(searchKey: String?, filters: ProductFilters?) -> [Product]
}

public final class ProductRepositoryImpl: ProductRepository {
    private let useMockData: Bool
    private let mockData: [Product]
    private let baseURL: URL?

    public init(useMockData: Bool = true, baseURL: URL? = nil) {
        self.useMockData = useMockData
        self.baseURL = baseURL
        if useMockData {
            self.mockData = Self.generateMockData()
        } else {
            self.mockData = []
        }
    }

    public func getAll(searchKey: String?, filters: ProductFilters?) -> [Product] {
        if useMockData {
            var results = mockData
            if let key = searchKey?.lowercased(), !key.isEmpty {
                results = results.filter { product in
                    let inName = product.productName.lowercased().contains(key)
                    let inBrand = product.brandName?.lowercased().contains(key) ?? false
                    let inTag = product.productIdTag?.lowercased().contains(key) ?? false
                    let inVendor = product.vendorName?.lowercased().contains(key) ?? false
                    return inName || inBrand || inTag || inVendor
                }
            }
            if let f = filters {
                if let category = f.categoryName {
                    results = results.filter {
                        (($0.secondCategoryName ?? "").lowercased() == category.lowercased()) ||
                        (($0.thirdCategoryName ?? "").lowercased() == category.lowercased())
                    }
                }
                if let secondCat = f.secondCategoryName {
                    results = results.filter { ($0.secondCategoryName ?? "").lowercased() == secondCat.lowercased() }
                }
                if let thirdCat = f.thirdCategoryName {
                    results = results.filter { ($0.thirdCategoryName ?? "").lowercased() == thirdCat.lowercased() }
                }
                if let brand = f.brandName {
                    results = results.filter { ($0.brandName ?? "").lowercased().contains(brand.lowercased()) }
                }
                if let vendor = f.vendorName {
                    results = results.filter { ($0.vendorName ?? "").lowercased().contains(vendor.lowercased()) }
                }
                if let minP = f.minPrice {
                    results = results.filter { ($0.productPerUnitPrice ?? 0) >= minP }
                }
                if let maxP = f.maxPrice {
                    results = results.filter { ($0.productPerUnitPrice ?? 0) <= maxP }
                }
                if let minStock = f.minStock {
                    results = results.filter { ($0.productUnitStock ?? 0) >= minStock }
                }
                if let maxStock = f.maxStock {
                    results = results.filter { ($0.productUnitStock ?? 0) <= maxStock }
                }
            }
            return results
        } else {
            guard let url = buildURL(searchKey: searchKey, filters: filters) else {
                return []
            }
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            let semaphore = DispatchSemaphore(value: 0)
            var fetched: [Product] = []
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                if let data = data {
                    fetched = Self.parseAPIResponse(data: data)
                }
                semaphore.signal()
            }
            task.resume()
            _ = semaphore.wait(timeout: .now() + 15)
            return fetched
        }
    }

    private func buildURL(searchKey: String?, filters: ProductFilters?) -> URL? {
        guard let base = baseURL ?? URL(string: "https://example.com/api/products") else { return nil }
        var components = URLComponents(url: base, resolvingAgainstBaseURL: false)
        var queryItems: [URLQueryItem] = []
        if let key = searchKey, !key.isEmpty {
            queryItems.append(URLQueryItem(name: "search", value: key))
        }
        if let f = filters {
            if let category = f.categoryName {
                queryItems.append(URLQueryItem(name: "categoryName", value: category))
            }
            if let second = f.secondCategoryName {
                queryItems.append(URLQueryItem(name: "secondCategoryName", value: second))
            }
            if let third = f.thirdCategoryName {
                queryItems.append(URLQueryItem(name: "thirdCategoryName", value: third))
            }
            if let brand = f.brandName {
                queryItems.append(URLQueryItem(name: "brandName", value: brand))
            }
            if let vendor = f.vendorName {
                queryItems.append(URLQueryItem(name: "vendorName", value: vendor))
            }
            if let minP = f.minPrice {
                queryItems.append(URLQueryItem(name: "minPrice", value: String(minP)))
            }
            if let maxP = f.maxPrice {
                queryItems.append(URLQueryItem(name: "maxPrice", value: String(maxP)))
            }
            if let minStock = f.minStock {
                queryItems.append(URLQueryItem(name: "minStock", value: String(minStock)))
            }
            if let maxStock = f.maxStock {
                queryItems.append(URLQueryItem(name: "maxStock", value: String(maxStock)))
            }
        }
        components?.queryItems = queryItems.isEmpty ? nil : queryItems
        return components?.url
    }

    private static func parseAPIResponse(data: Data) -> [Product] {
        var products: [Product] = []
        do {
            if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]] {
                products = json.compactMap { dict in
                    return Self.mapAPIProductToProduct(dict: dict)
                }
            }
        } catch {
        }
        return products
    }

    private static func mapAPIProductToProduct(dict: [String: Any]) -> Product? {
        guard let productId = dict["productId"] as? String,
              let productName = dict["productName"] as? String else { return nil }
        let productIdTag = dict["productIdTag"] as? String
        let brandName = dict["brandName"] as? String
        let unitStock = dict["productUnitStock"] as? Int
        let price = dict["productPerUnitPrice"] as? Double
        let discount = dict["productDiscountRate"] as? Double
        let msrp = dict["productMSRP"] as? Double
        let secondCat = dict["secondCategoryName"] as? String
        let thirdCat = dict["thirdCategoryName"] as? String
        let vendor = dict["vendorName"] as? String

        return Product(
            productId: productId,
            productName: productName,
            productIdTag: productIdTag,
            brandName: brandName,
            productUnitStock: unitStock,
            productPerUnitPrice: price,
            productDiscountRate: discount,
            productMSRP: msrp,
            secondCategoryName: secondCat,
            thirdCategoryName: thirdCat,
            vendorName: vendor
        )
    }

    private static func generateMockData() -> [Product] {
        return [
            Product(
                productId: "P001",
                productName: "Wireless Bluetooth Headphones",
                productIdTag: "WBH-001",
                brandName: "SoundX",
                productUnitStock: 25,
                productPerUnitPrice: 79.99,
                productDiscountRate: 0.10,
                productMSRP: 89.99,
                secondCategoryName: "Audio",
                thirdCategoryName: "Headphones",
                vendorName: "TechVendor"
            ),
            Product(
                productId: "P002",
                productName: "Smartphone Case",
                productIdTag: "SPC-101",
                brandName: "CaseForge",
                productUnitStock: 120,
                productPerUnitPrice: 9.99,
                productDiscountRate: 0.0,
                productMSRP: 14.99,
                secondCategoryName: "Accessories",
                thirdCategoryName: "Phone Cases",
                vendorName: "CaseMakers"
            ),
            Product(
                productId: "P003",
                productName: "4K Action Camera",
                productIdTag: "AC-4K",
                brandName: "Pulse",
                productUnitStock: 7,
                productPerUnitPrice: 199.0,
                productDiscountRate: 0.15,
                productMSRP: 249.0,
                secondCategoryName: "Cameras",
                thirdCategoryName: "Action",
                vendorName: "AdventureLtd"
            ),
            Product(
                productId: "P004",
                productName: "USB-C Charger 60W",
                productIdTag: "USBC-60W",
                brandName: "PowerHub",
                productUnitStock: 60,
                productPerUnitPrice: 14.99,
                productDiscountRate: 0.05,
                productMSRP: 19.99,
                secondCategoryName: "Accessories",
                thirdCategoryName: "Chargers",
                vendorName: "VoltSource"
            ),
            Product(
                productId: "P005",
                productName: "Mechanical Keyboard",
                productIdTag: "MK-88",
                brandName: "KeyForge",
                productUnitStock: 30,
                productPerUnitPrice: 89.0,
                productDiscountRate: 0.20,
                productMSRP: 109.0,
                secondCategoryName: "Peripherals",
                thirdCategoryName: "Keyboards",
                vendorName: "TypeLabs"
            ),
        ]
    }
}