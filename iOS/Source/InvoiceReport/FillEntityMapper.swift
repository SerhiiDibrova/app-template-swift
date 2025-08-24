import Foundation

struct CustomerDto {
    var id: String?
    var name: String?
    var email: String?
}

struct InvoiceItemDto {
    var id: String?
    var name: String?
    var quantity: Int?
    var unitPrice: Double?
    var total: Double?
}

struct InvoiceDto {
    var id: String?
    var date: Date?
    var total: Double?
    var currency: String?
    var customer: CustomerDto?
    var status: String?
    var items: [InvoiceItemDto]?
}

struct InvoiceDetailDto {
    var id: String?
    var date: Date?
    var total: Double?
    var currency: String?
    var customer: CustomerDto?
    var items: [InvoiceItemDto]?
}

final class FillEntityMapper {
    
    static func mapInvoices(from json: Data) -> [InvoiceDto] {
        if let dtos = decodeInvoicesViaAPIPaths(json: json) {
            return dtos
        }
        return manualInvoices(from: json)
    }
    
    static func mapInvoiceDetail(from json: Data) -> InvoiceDetailDto {
        if let detail = decodeInvoiceDetailViaAPIPaths(json: json) {
            return detail
        }
        return manualInvoiceDetail(from: json)
    }
    
    private static func decodeInvoicesViaAPIPaths(json: Data) -> [InvoiceDto]? {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            if let wrapper = try? decoder.decode(APIInvoicesWrapper.self, from: json) {
                var apiInvoices: [APIInvoice] = []
                if let inv = wrapper.invoices {
                    apiInvoices = inv
                } else if let d = wrapper.data {
                    apiInvoices = d
                }
                if apiInvoices.isEmpty {
                    if let arr = try? decoder.decode([APIInvoice].self, from: json) {
                        apiInvoices = arr
                    }
                }
                if apiInvoices.isEmpty { return nil }
                let dtos = apiInvoices.map { mapFromAPIInvoice($0) }
                return dtos
            } else {
                if let arr = try? decoder.decode([APIInvoice].self, from: json) {
                    let dtos = arr.map { mapFromAPIInvoice($0) }
                    return dtos
                }
            }
        } catch {
            // fall through to manual parsing
        }
        return nil
    }
    
    private static func decodeInvoiceDetailViaAPIPaths(json: Data) -> InvoiceDetailDto? {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            if let detailWrapper = try? decoder.decode(APIInvoiceDetailWrapper.self, from: json) {
                if let inv = detailWrapper.invoice {
                    return mapFromAPIInvoiceDetail(inv)
                }
            }
            if let apiInv = try? decoder.decode(APIInvoice.self, from: json) {
                return mapFromAPIInvoiceDetail(apiInv)
            }
        } catch {
            // ignore and fall back
        }
        return nil
    }
    
    private static func manualInvoices(from json: Data) -> [InvoiceDto] {
        var result: [InvoiceDto] = []
        guard let jsonObj = try? JSONSerialization.jsonObject(with: json, options: []) else { return result }
        var invoicesArray: [[String: Any]] = []
        
        if let dict = jsonObj as? [String: Any] {
            if let arr = dict["invoices"] as? [[String: Any]] {
                invoicesArray = arr
            } else if let arr = dict["data"] as? [[String: Any]] {
                invoicesArray = arr
            } else {
                for value in dict.values {
                    if let arr = value as? [[String: Any]] {
                        invoicesArray = arr
                        break
                    }
                }
            }
        } else if let arr = jsonObj as? [[String: Any]] {
            invoicesArray = arr
        }
        
        for item in invoicesArray {
            result.append(manualInvoiceFrom(dict: item))
        }
        return result
    }
    
    private static func manualInvoiceDetail(from json: Data) -> InvoiceDetailDto {
        guard let dict = (try? JSONSerialization.jsonObject(with: json, options: [])) as? [String: Any] else {
            return InvoiceDetailDto(id: nil, date: nil, total: nil, currency: nil, customer: nil, items: nil)
        }
        var detailDict: [String: Any] = [:]
        if let invoiceDict = dict["invoice"] as? [String: Any] {
            detailDict = invoiceDict
        } else {
            detailDict = dict
        }
        let id = detailDict["id"] as? String
        let date = dateFromString(detailDict["date"] as? String)
        let total = toDouble(detailDict["total"])
        let currency = detailDict["currency"] as? String
        let customer = parseCustomer(from: detailDict["customer"] as? [String: Any])
        let items = parseItems(from: detailDict["items"] as? [[String: Any]])
        return InvoiceDetailDto(id: id, date: date, total: total, currency: currency, customer: customer, items: items)
    }
    
    private static func manualInvoiceFrom(dict: [String: Any]) -> InvoiceDto {
        let id = dict["id"] as? String
        let date = dateFromString(dict["date"] as? String)
        let total = toDouble(dict["total"])
        let currency = dict["currency"] as? String
        let status = dict["status"] as? String
        let customer = parseCustomer(from: dict["customer"] as? [String: Any])
        let items = parseItems(from: dict["items"] as? [[String: Any]])
        return InvoiceDto(id: id, date: date, total: total, currency: currency, customer: customer, status: status, items: items)
    }
    
    private static func parseCustomer(from dict: [String: Any]?) -> CustomerDto? {
        guard let d = dict else { return nil }
        let id = d["id"] as? String
        let name = d["name"] as? String
        let email = d["email"] as? String
        return CustomerDto(id: id, name: name, email: email)
    }
    
    private static func parseItems(from arr: [[String: Any]]?) -> [InvoiceItemDto]? {
        guard let itemsArray = arr else { return nil }
        var items: [InvoiceItemDto] = []
        for itemDict in itemsArray {
            items.append(parseItem(from: itemDict))
        }
        return items
    }
    
    private static func parseItem(from dict: [String: Any]) -> InvoiceItemDto {
        let id = dict["id"] as? String
        let name = dict["name"] as? String
        let quantity = toInt(dict["quantity"])
        var unitPrice = toDouble(dict["unitPrice"])
        if unitPrice == nil {
            unitPrice = toDouble(dict["price"])
        }
        let total = toDouble(dict["total"]) ?? toDouble(dict["lineTotal"])
        return InvoiceItemDto(id: id, name: name, quantity: quantity, unitPrice: unitPrice, total: total)
    }
    
    private static func toDouble(_ value: Any?) -> Double? {
        if let d = value as? Double { return d }
        if let i = value as? Int { return Double(i) }
        if let s = value as? String { return Double(s) }
        return nil
    }
    
    private static func toInt(_ value: Any?) -> Int? {
        if let i = value as? Int { return i }
        if let s = value as? String { return Int(s) }
        if let d = value as? Double { return Int(d) }
        return nil
    }
    
    private static func dateFromString(_ str: String?) -> Date? {
        guard let s = str, !s.isEmpty else { return nil }
        if let d = tryParseDateUsingISO8601(s) { return d }
        let df = DateFormatter()
        df.locale = Locale.current
        df.timeZone = TimeZone.current
        df.dateFormat = "yyyy-MM-dd"
        return df.date(from: s)
    }
    
    private static func tryParseDateUsingISO8601(_ string: String) -> Date? {
        let isoFmt = ISO8601DateFormatter()
        isoFmt.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = isoFmt.date(from: string) { return d }
        isoFmt.formatOptions = [.withInternetDateTime]
        return isoFmt.date(from: string)
    }
    
    private struct APIInvoiceDetailWrapper: Decodable {
        let invoice: APIInvoice?
    }
    private struct APIInvoicesWrapper: Decodable {
        let invoices: [APIInvoice]?
        let data: [APIInvoice]?
    }
    private struct APIInvoice: Decodable {
        let id: String?
        let date: String?
        let total: Double?
        let currency: String?
        let status: String?
        let customer: APICustomer?
        let items: [APIItem]?
    }
    private struct APICustomer: Decodable {
        let id: String?
        let name: String?
        let email: String?
    }
    private struct APIItem: Decodable {
        let id: String?
        let name: String?
        let quantity: Int?
        let unitPrice: Double?
        let price: Double?
        let total: Double?
    }
    
    private static func mapFromAPIInvoice(_ api: APIInvoice) -> InvoiceDto {
        let id = api.id
        let date = dateFromString(api.date)
        let total = api.total
        let currency = api.currency
        let status = api.status
        let customer = mapFromAPICustomer(api.customer)
        let items = api.items?.map { mapFromAPIItem($0) }
        return InvoiceDto(id: id, date: date, total: total, currency: currency, customer: customer, status: status, items: items)
    }
    
    private static func mapFromAPIInvoiceDetail(_ api: APIInvoice) -> InvoiceDetailDto {
        let id = api.id
        let date = dateFromString(api.date)
        let total = api.total
        let currency = api.currency
        let customer = mapFromAPICustomer(api.customer)
        let items = api.items?.map { mapFromAPIItem($0) }
        return InvoiceDetailDto(id: id, date: date, total: total, currency: currency, customer: customer, items: items)
    }
    
    private static func mapFromAPICustomer(_ api: APICustomer?) -> CustomerDto? {
        guard let c = api else { return nil }
        return CustomerDto(id: c.id, name: c.name, email: c.email)
    }
    
    private static func mapFromAPIItem(_ api: APIItem) -> InvoiceItemDto {
        let id = api.id
        let name = api.name
        let quantity = api.quantity
        var unitPrice = api.unitPrice
        if unitPrice == nil {
            unitPrice = api.price
        }
        let total = api.total
        return InvoiceItemDto(id: id, name: name, quantity: quantity, unitPrice: unitPrice, total: total)
    }
}