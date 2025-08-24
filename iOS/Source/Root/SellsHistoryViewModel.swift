package SellsHistory

import Foundation

class SellsHistoryViewModel {

    private var ordersRepo: OrdersRepoProtocol
    public var orders: [OrderHistory] = [] {
        didSet {
            if Thread.isMainThread {
                onUpdate?()
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.onUpdate?()
                }
            }
        }
    }
    public var onUpdate: (() -> Void)?

    init() {
        self.ordersRepo = OrdersRepo()
    }

    init(repo: OrdersRepoProtocol) {
        self.ordersRepo = repo
    }

    func load(searchKey: String?) {
        ordersRepo.getAllOrderHistory(searchKey: searchKey) { [weak self] results in
            guard let self = self else { return }
            DispatchQueue.main.async {
                self.orders = results
            }
        }
    }
}