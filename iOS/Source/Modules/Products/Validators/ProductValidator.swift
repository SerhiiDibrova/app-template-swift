import Foundation

enum ProductValidator {
    private static let maxProductNameLength = 256
    private static let maxSkuLength = 64
    private static let maxBarcodeLength = 64
    private static let maxVendorLength = 128
    private static let decimalPattern = "^[0-9]+(?:\\.[0-9]{1,2})?$"

    static func validateProductName(_ name: String?) -> String? {
        guard let raw = name?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return NSLocalizedString("product_name_required", comment: "")
        }
        return raw.count <= maxProductNameLength ? nil : NSLocalizedString("product_name_too_long", comment: "")
    }

    static func validateSKU(_ sku: String?) -> String? {
        guard let raw = sku?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return NSLocalizedString("sku_required", comment: "")
        }
        return raw.count <= maxSkuLength ? nil : NSLocalizedString("sku_too_long", comment: "")
    }

    static func validateCost(_ cost: String?) -> String? {
        guard let raw = cost?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return NSLocalizedString("cost_required", comment: "")
        }
        guard matches(raw, pattern: decimalPattern) else {
            return NSLocalizedString("cost_invalid_precision", comment: "")
        }
        if let value = parseDecimal(raw) {
            if value < Decimal.zero {
                return NSLocalizedString("cost_negative", comment: "")
            }
        } else {
            return NSLocalizedString("cost_invalid_precision", comment: "")
        }
        return nil
    }

    static func validatePrice(_ price: String?) -> String? {
        guard let raw = price?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return NSLocalizedString("price_required", comment: "")
        }
        guard matches(raw, pattern: decimalPattern) else {
            return NSLocalizedString("price_invalid_precision", comment: "")
        }
        if let value = parseDecimal(raw) {
            if value <= Decimal.zero {
                return NSLocalizedString("price_must_be_greater_than_zero", comment: "")
            }
        } else {
            return NSLocalizedString("price_invalid_precision", comment: "")
        }
        return nil
    }

    static func validateCategory(_ categoryId: Int?) -> String? {
        guard let id = categoryId, id > 0 else {
            return NSLocalizedString("category_not_selected", comment: "")
        }
        return nil
    }

    static func validateBarcode(_ barcode: String?) -> String? {
        guard let value = barcode?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        return value.count <= maxBarcodeLength ? nil : NSLocalizedString("barcode_too_long", comment: "")
    }

    static func validateVendor(_ vendor: String?) -> String? {
        guard let value = vendor?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        return value.count <= maxVendorLength ? nil : NSLocalizedString("vendor_too_long", comment: "")
    }

    private static func matches(_ value: String, pattern: String) -> Bool {
        return value.range(of: pattern, options: .regularExpression) != nil
    }

    private static func parseDecimal(_ value: String) -> Decimal? {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = false
        if let number = formatter.number(from: value) {
            return number.decimalValue
        }
        return nil
    }
}