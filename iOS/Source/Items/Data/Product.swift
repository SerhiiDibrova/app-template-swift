import Foundation

struct Product: Equatable {
    var id: String?
    var tag: String?
    var name: String?
    var brandName: String?
    var status: String?
    var MSRP: String?
    var pricePerUnit: String?
    var quantityPerUnit: String?
    var discountRate: String?
    var unitStock: String?
    var size: String?
    var color: String?
    var weight: String?
    var discount: String?

    init() { }

    static func initFromUI(data: [String: String]) -> Product {
        var product = Product()
        product.id = data["id"]
        product.tag = data["tag"]
        product.name = data["name"]
        product.brandName = data["brandName"]
        product.status = data["status"]
        product.MSRP = data["MSRP"]
        product.pricePerUnit = data["pricePerUnit"]
        product.quantityPerUnit = data["quantityPerUnit"]
        product.discountRate = data["discountRate"]
        product.unitStock = data["unitStock"]
        product.size = data["size"]
        product.color = data["color"]
        product.weight = data["weight"]
        product.discount = data["discount"]
        return product
    }

    func toDictionary() -> [String: String] {
        return [
            "id": id ?? "",
            "tag": tag ?? "",
            "name": name ?? "",
            "brandName": brandName ?? "",
            "status": status ?? "",
            "MSRP": MSRP ?? "",
            "pricePerUnit": pricePerUnit ?? "",
            "quantityPerUnit": quantityPerUnit ?? "",
            "discountRate": discountRate ?? "",
            "unitStock": unitStock ?? "",
            "size": size ?? "",
            "color": color ?? "",
            "weight": weight ?? "",
            "discount": discount ?? ""
        ]
    }
}