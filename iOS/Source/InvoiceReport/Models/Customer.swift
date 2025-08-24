import Foundation

public protocol Address {
    var street: String { get }
    var city: String { get }
    var state: String? { get }
    var postalCode: String? { get }
    var country: String { get }
}

public protocol CustomerDomainModel {
    var name: String { get }
    var email: String? { get }
    var phone: String? { get }
    var address: Address { get }
}