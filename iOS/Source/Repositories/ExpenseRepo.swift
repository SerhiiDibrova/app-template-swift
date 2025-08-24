import Foundation

public struct Expense: Identifiable, Equatable {
    public var id: String
    public var amount: Double
    public var date: Date
    public var category: String
    public var vendor: String
    public var notes: String?
    
    public init(id: String, amount: Double, date: Date, category: String, vendor: String, notes: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.vendor = vendor
        self.notes = notes
    }
}

public struct ExpenseFilter {
    public var categoryId: String?
    public var minDate: Date?
    public var maxDate: Date?
    public var minAmount: Double?
    public var maxAmount: Double?
    
    public init(categoryId: String? = nil, minDate: Date? = nil, maxDate: Date? = nil, minAmount: Double? = nil, maxAmount: Double? = nil) {
        self.categoryId = categoryId
        self.minDate = minDate
        self.maxDate = maxDate
        self.minAmount = minAmount
        self.maxAmount = maxAmount
    }
}

public enum RepoError: LocalizedError {
    case notFound(id: String)
    case storageError(message: String)
    case invalidInput
    
    public var errorDescription: String? {
        switch self {
        case .notFound(let id):
            return String(format: NSLocalizedString("Expense not found for id %@", comment: ""), id)
        case .storageError(let message):
            return NSLocalizedString(message, comment: "")
        case .invalidInput:
            return NSLocalizedString("Invalid input", comment: "")
        }
    }
}

public protocol ExpenseRepository {
    func listExpenses(filter: ExpenseFilter?, completion: @escaping (Result<[Expense], RepoError>) -> Void)
    func addExpense(_ expense: Expense, completion: @escaping (Result<Expense, RepoError>) -> Void)
    func updateExpense(_ expense: Expense, completion: @escaping (Result<Expense, RepoError>) -> Void)
    func deleteExpense(id: String, completion: @escaping (Result<Void, RepoError>) -> Void)
    func totalExpenses(completion: @escaping (Result<Double, RepoError>) -> Void)
    func expensesByCategory(categoryId: String, completion: @escaping (Result<[Expense], RepoError>) -> Void)
}

public protocol RepositoryProtocol {
    associatedtype Model
    func fetchAll(completion: @escaping (Result<[Model], RepoError>) -> Void)
    func fetchById(_ id: String, completion: @escaping (Result<Model?, RepoError>) -> Void)
    func save(_ model: Model, completion: @escaping (Result<Model, RepoError>) -> Void)
    func delete(_ id: String, completion: @escaping (Result<Void, RepoError>) -> Void)
    func healthCheck(completion: @escaping (Result<Void, RepoError>) -> Void)
}

public final class ExpenseRepoImpl: ExpenseRepository, RepositoryProtocol {
    public typealias Model = Expense
    
    private var store: [String: Expense]
    private let queue: DispatchQueue
    
    public init(initialData: [Expense] = []) {
        self.store = [:]
        for e in initialData {
            self.store[e.id] = e
        }
        self.queue = DispatchQueue(label: "ExpenseRepoQueue", qos: .userInitiated, attributes: .concurrent)
    }
    
    // Runtime-facing API
    public func listExpenses(filter: ExpenseFilter?, completion: @escaping (Result<[Expense], RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            var results = Array(self.store.values)
            if let f = filter {
                if let cat = f.categoryId {
                    results = results.filter { $0.category == cat }
                }
                if let minDate = f.minDate {
                    results = results.filter { $0.date >= minDate }
                }
                if let maxDate = f.maxDate {
                    results = results.filter { $0.date <= maxDate }
                }
                if let minAmt = f.minAmount {
                    results = results.filter { $0.amount >= minAmt }
                }
                if let maxAmt = f.maxAmount {
                    results = results.filter { $0.amount <= maxAmt }
                }
            }
            completion(.success(results))
        }
    }
    
    public func addExpense(_ expense: Expense, completion: @escaping (Result<Expense, RepoError>) -> Void) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if self.store[expense.id] != nil {
                completion(.failure(.storageError(message: NSLocalizedString("Expense already exists with the given id", comment: ""))))
                return
            }
            self.store[expense.id] = expense
            completion(.success(expense))
        }
    }
    
    public func updateExpense(_ expense: Expense, completion: @escaping (Result<Expense, RepoError>) -> Void) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if self.store[expense.id] == nil {
                completion(.failure(.notFound(id: expense.id)))
                return
            }
            self.store[expense.id] = expense
            completion(.success(expense))
        }
    }
    
    public func deleteExpense(id: String, completion: @escaping (Result<Void, RepoError>) -> Void) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if self.store.removeValue(forKey: id) == nil {
                completion(.failure(.notFound(id: id)))
                return
            }
            completion(.success(()))
        }
    }
    
    public func totalExpenses(completion: @escaping (Result<Double, RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            let total = self.store.values.reduce(0.0) { $0 + $1.amount }
            completion(.success(total))
        }
    }
    
    public func expensesByCategory(categoryId: String, completion: @escaping (Result<[Expense], RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            let results = self.store.values.filter { $0.category == categoryId }
            completion(.success(Array(results)))
        }
    }
    
    // Bootstrap-facing surface
    public func fetchAll(completion: @escaping (Result<[Expense], RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            completion(.success(Array(self.store.values)))
        }
    }
    
    public func fetchById(_ id: String, completion: @escaping (Result<Expense?, RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let self = self else { return }
            let expense = self.store[id]
            completion(.success(expense))
        }
    }
    
    public func save(_ model: Expense, completion: @escaping (Result<Expense, RepoError>) -> Void) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self.store[model.id] = model
            completion(.success(model))
        }
    }
    
    public func delete(_ id: String, completion: @escaping (Result<Void, RepoError>) -> Void) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if self.store.removeValue(forKey: id) == nil {
                completion(.failure(.notFound(id: id)))
                return
            }
            completion(.success(()))
        }
    }
    
    public func healthCheck(completion: @escaping (Result<Void, RepoError>) -> Void) {
        queue.async { [weak self] in
            guard let _ = self else {
                completion(.failure(.storageError(message: NSLocalizedString("Repository not initialized", comment: ""))))
                return
            }
            completion(.success(()))
        }
    }
}