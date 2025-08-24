import Foundation

public protocol OrdersRepoProtocol {
    func getAllOrderHistory(searchKey: String?) -> [OrderHistory]
}