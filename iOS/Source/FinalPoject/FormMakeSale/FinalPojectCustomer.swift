import Foundation

struct FinalPojectCustomer: Codable, Equatable {
    var customerName: String
    var customerEmail: String
    var customerPhone: String
    var customerAddress: String
    var payDate: Date
    var payStatus: String
    var payMethod: String
    var barcode: String

    init(customerName: String = "", customerEmail: String = "", customerPhone: String = "", customerAddress: String = "", payDate: Date = Date(), payStatus: String = "", payMethod: String = "", barcode: String = "") {
        self.customerName = customerName
        self.customerEmail = customerEmail
        self.customerPhone = customerPhone
        self.customerAddress = customerAddress
        self.payDate = payDate
        self.payStatus = payStatus
        self.payMethod = payMethod
        self.barcode = barcode
    }

    func formattedPayDate(format: String = "yyyy-MM-dd") -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter.string(from: payDate)
    }

    func isValid() -> Bool {
        if customerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return false
        }
        if !customerEmail.isEmpty {
            if !FinalPojectCustomer.isValidEmail(customerEmail) {
                return false
            }
        }
        return true
    }

    private static func isValidEmail(_ email: String) -> Bool {
        let regex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }

    func toDictionary() -> [String: Any] {
        return [
            "customerName": customerName,
            "customerEmail": customerEmail,
            "customerPhone": customerPhone,
            "customerAddress": customerAddress,
            "payDate": payDate.timeIntervalSince1970,
            "payStatus": payStatus,
            "payMethod": payMethod,
            "barcode": barcode
        ]
    }

    static func defaultInstance() -> FinalPojectCustomer {
        return FinalPojectCustomer()
    }
}