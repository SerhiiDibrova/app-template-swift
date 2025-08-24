package com.example.app

import Foundation

public struct Product {
    public var pID: String?
    public var pTag: String?
    public var pName: String?
    public var pDescription: String?
    public var pPrice: String?
    public var pCost: String?
    public var pQuantity: String?
    public var pSKU: String?
    public var pBarcode: String?
    public var pCategory: String?
    public var pBrand: String?
    public var pColor: String?
    public var pSize: String?
    public var pWeight: String?

    public init(pID: String? = nil,
                pTag: String? = nil,
                pName: String? = nil,
                pDescription: String? = nil,
                pPrice: String? = nil,
                pCost: String? = nil,
                pQuantity: String? = nil,
                pSKU: String? = nil,
                pBarcode: String? = nil,
                pCategory: String? = nil,
                pBrand: String? = nil,
                pColor: String? = nil,
                pSize: String? = nil,
                pWeight: String? = nil) {
        self.pID = pID
        self.pTag = pTag
        self.pName = pName
        self.pDescription = pDescription
        self.pPrice = pPrice
        self.pCost = pCost
        self.pQuantity = pQuantity
        self.pSKU = pSKU
        self.pBarcode = pBarcode
        self.pCategory = pCategory
        self.pBrand = pBrand
        self.pColor = pColor
        self.pSize = pSize
        self.pWeight = pWeight
    }

    public static func createPlaceholder() -> Product {
        return Product()
    }
}

public final class FillEntityMapper {
    public static func mapUIStateToProduct(_ uiState: [String: String]) -> Product {
        func value(forKey key: String) -> String? {
            guard let raw = uiState[key] else { return nil }
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }

        let p = Product(
            pID: value(forKey: "pID"),
            pTag: value(forKey: "pTag"),
            pName: value(forKey: "pName"),
            pDescription: value(forKey: "pDescription"),
            pPrice: value(forKey: "pPrice"),
            pCost: value(forKey: "pCost"),
            pQuantity: value(forKey: "pQuantity"),
            pSKU: value(forKey: "pSKU"),
            pBarcode: value(forKey: "pBarcode"),
            pCategory: value(forKey: "pCategory"),
            pBrand: value(forKey: "pBrand"),
            pColor: value(forKey: "pColor"),
            pSize: value(forKey: "pSize"),
            pWeight: value(forKey: "pWeight")
        )
        return p
    }

    public static func mapProductToUI(_ product: Product) -> [String: String] {
        var uiState: [String: String] = [:]

        func assign(_ key: String, _ value: String?) {
            if let v = value {
                let trimmed = v.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    uiState[key] = trimmed
                }
            }
        }

        assign("pID", product.pID)
        assign("pTag", product.pTag)
        assign("pName", product.pName)
        assign("pDescription", product.pDescription)
        assign("pPrice", product.pPrice)
        assign("pCost", product.pCost)
        assign("pQuantity", product.pQuantity)
        assign("pSKU", product.pSKU)
        assign("pBarcode", product.pBarcode)
        assign("pCategory", product.pCategory)
        assign("pBrand", product.pBrand)
        assign("pColor", product.pColor)
        assign("pSize", product.pSize)
        assign("pWeight", product.pWeight)

        return uiState
    }
}