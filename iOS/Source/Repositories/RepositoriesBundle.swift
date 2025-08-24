package iOS.Repositories

import Foundation

protocol Disposable {
    func dispose()
}

struct Expense {
    let id: String
    let amount: Double
    let date: Date?
}

struct Order {
    let id: String
    let total: Double
    let date: Date?
}

struct User {
    let id: String
    let name: String
}

struct Product {
    let id: String
    let name: String
}

struct MasterCategory {
    let id: String
    let name: String
}

struct Vendor {
    let id: String
    let name: String
}

struct ThirdCategory {
    let id: String
    let name: String
}

class DataContext: Disposable {
    private(set) var isDisposed: Bool = false

    func dispose() {
        isDisposed = true
    }
}

class ExpenseRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllExpenses() -> [Expense] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class OrdersRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllOrders() -> [Order] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class UsersRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllUsers() -> [User] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class ProductsRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllProducts() -> [Product] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class MasterCategoriesRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllMasterCategories() -> [MasterCategory] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class VendorsRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllVendors() -> [Vendor] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

class ThirdCategoriesRepo: Disposable {
    private let dataContext: DataContext

    init(dataContext: DataContext) {
        self.dataContext = dataContext
    }

    func fetchAllThirdCategories() -> [ThirdCategory] {
        return []
    }

    func dispose() {
        // Cleanup resources if any
    }
}

protocol RepositoriesBundleProtocol: Disposable {
    var dataContext: DataContext { get }
    var expenseRepo: ExpenseRepo { get }
    var ordersRepo: OrdersRepo { get }
    var usersRepo: UsersRepo { get }
    var productsRepo: ProductsRepo { get }
    var masterCategoriesRepo: MasterCategoriesRepo { get }
    var vendorsRepo: VendorsRepo { get }
    var thirdCategoriesRepo: ThirdCategoriesRepo { get }

    init(sharedDataContext: DataContext?)
}

class RepositoriesBundle: RepositoriesBundleProtocol {
    let dataContext: DataContext
    let expenseRepo: ExpenseRepo
    let ordersRepo: OrdersRepo
    let usersRepo: UsersRepo
    let productsRepo: ProductsRepo
    let masterCategoriesRepo: MasterCategoriesRepo
    let vendorsRepo: VendorsRepo
    let thirdCategoriesRepo: ThirdCategoriesRepo

    required init(sharedDataContext: DataContext? = nil) {
        self.dataContext = sharedDataContext ?? DataContext()
        self.expenseRepo = ExpenseRepo(dataContext: self.dataContext)
        self.ordersRepo = OrdersRepo(dataContext: self.dataContext)
        self.usersRepo = UsersRepo(dataContext: self.dataContext)
        self.productsRepo = ProductsRepo(dataContext: self.dataContext)
        self.masterCategoriesRepo = MasterCategoriesRepo(dataContext: self.dataContext)
        self.vendorsRepo = VendorsRepo(dataContext: self.dataContext)
        self.thirdCategoriesRepo = ThirdCategoriesRepo(dataContext: self.dataContext)
    }

    func dispose() {
        expenseRepo.dispose()
        ordersRepo.dispose()
        usersRepo.dispose()
        productsRepo.dispose()
        masterCategoriesRepo.dispose()
        vendorsRepo.dispose()
        thirdCategoriesRepo.dispose()
        dataContext.dispose()
    }
}

protocol RepositoriesBundleFactory {
    func makeBundle(with sharedDataContext: DataContext?) -> RepositoriesBundleProtocol
}

class DefaultRepositoriesBundleFactory: RepositoriesBundleFactory {
    func makeBundle(with sharedDataContext: DataContext?) -> RepositoriesBundleProtocol {
        return RepositoriesBundle(sharedDataContext: sharedDataContext)
    }
}