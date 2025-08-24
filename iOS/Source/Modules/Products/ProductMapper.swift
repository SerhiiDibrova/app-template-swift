import Foundation

enum ProductMappingError: Error {
    case missingRequiredField(field: String)
    case invalidInt(field: String, value: String?)
    case invalidDecimal(field: String, value: String?)
}

final class ProductMapper {
    func mapFromViewModel(viewModel: FormAddProductViewModel) throws -> Product {
        let name = viewModel.name ?? ""
        let sku = viewModel.sku ?? ""
        let barcode = viewModel.barcode ?? ""
        let description = viewModel.description ?? ""

        guard let categoryIdStr = viewModel.categoryId, !categoryIdStr.isEmpty, let categoryId = Int(categoryIdStr) else {
            throw ProductMappingError.invalidInt(field: "categoryId", value: viewModel.categoryId)
        }

        var subCategoryId: Int? = nil
        if let sub = viewModel.subCategoryId, !sub.isEmpty {
            if let val = Int(sub) {
                subCategoryId = val
            } else {
                throw ProductMappingError.invalidInt(field: "subCategoryId", value: viewModel.subCategoryId)
            }
        }

        var vendorId: Int? = nil
        if let vend = viewModel.vendorId, !vend.isEmpty {
            if let val = Int(vend) {
                vendorId = val
            } else {
                throw ProductMappingError.invalidInt(field: "vendorId", value: viewModel.vendorId)
            }
        }

        guard let costStr = viewModel.cost, !costStr.isEmpty, let cost = Decimal(string: costStr) else {
            throw ProductMappingError.invalidDecimal(field: "cost", value: viewModel.cost)
        }

        guard let priceStr = viewModel.price, !priceStr.isEmpty, let price = Decimal(string: priceStr) else {
            throw ProductMappingError.invalidDecimal(field: "price", value: viewModel.price)
        }

        guard let quantityStr = viewModel.quantityOnHand, !quantityStr.isEmpty, let quantityOnHand = Int(quantityStr) else {
            throw ProductMappingError.invalidInt(field: "quantityOnHand", value: viewModel.quantityOnHand)
        }

        guard let reorderStr = viewModel.reorderLevel, !reorderStr.isEmpty, let reorderLevel = Int(reorderStr) else {
            throw ProductMappingError.invalidInt(field: "reorderLevel", value: viewModel.reorderLevel)
        }

        return Product(
            name: name,
            sku: sku,
            barcode: barcode,
            description: description,
            categoryId: categoryId,
            subCategoryId: subCategoryId,
            vendorId: vendorId,
            cost: cost,
            price: price,
            quantityOnHand: quantityOnHand,
            reorderLevel: reorderLevel
        )
    }

    func mapToViewModel(product: Product) -> FormAddProductViewModel {
        let viewModel = FormAddProductViewModel()
        viewModel.name = product.name
        viewModel.sku = product.sku
        viewModel.barcode = product.barcode
        viewModel.description = product.description
        viewModel.categoryId = String(product.categoryId)

        if let subId = product.subCategoryId {
            viewModel.subCategoryId = String(subId)
        } else {
            viewModel.subCategoryId = nil
        }

        if let vend = product.vendorId {
            viewModel.vendorId = String(vend)
        } else {
            viewModel.vendorId = nil
        }

        viewModel.cost = product.cost.description
        viewModel.price = product.price.description
        viewModel.quantityOnHand = String(product.quantityOnHand)
        viewModel.reorderLevel = String(product.reorderLevel)

        return viewModel
    }
}