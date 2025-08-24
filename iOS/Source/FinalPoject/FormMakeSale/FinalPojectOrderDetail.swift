package FinalPojectOrderDetail.swift
import Foundation

struct FinalPojectOrderDetail: Equatable, Hashable {
    let productId: Int
    let productName: String
    let brandName: String
    let productUnitPrice: Double
    var quantity: Int

    var totalLine: Double {
        productUnitPrice * Double(quantity)
    }

    init(productId: Int, productName: String, brandName: String, productUnitPrice: Double, quantity: Int) {
        self.productId = productId
        self.productName = productName
        self.brandName = brandName
        self.productUnitPrice = productUnitPrice
        self.quantity = quantity
    }
}