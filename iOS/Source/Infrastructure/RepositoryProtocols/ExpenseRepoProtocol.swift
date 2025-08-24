import Foundation

public struct Expense: Identifiable, Equatable, Codable {
    public let id: UUID
    public var amount: Double
    public var date: Date
    public var category: String?
    public var note: String?

    public init(id: UUID = UUID(), amount: Double, date: Date, category: String? = nil, note: String? = nil) {
        self.id = id
        self.amount = amount
        self.date = date
        self.category = category
        self.note = note
    }
}

public struct DateRange: Codable, Equatable {
    public let startDate: Date
    public let endDate: Date

    public init(startDate: Date, endDate: Date) {
        self.startDate = startDate
        self.endDate = endDate
    }

    public func contains(_ date: Date) -> Bool {
        return date >= startDate && date <= endDate
    }

    public func contains(_ expense: Expense) -> Bool {
        return contains(expense.date)
    }
}

public enum ExpenseRepoError: Error, LocalizedError {
    case notFound
    case duplicate
    case invalidData
    case unknown(Error)
    case saveFailed

    public var errorDescription: String? {
        switch self {
        case .notFound:
            return "Expense not found."
        case .duplicate:
            return "Expense already exists."
        case .invalidData:
            return "Invalid expense data."
        case .unknown(let error):
            return error.localizedDescription
        case .saveFailed:
            return "Failed to save data."
        }
    }
}

public protocol ExpenseRepoProtocol {
    func totalExpenses(in dateRange: DateRange) async throws -> Double
    func fetchAllExpenses() async throws -> [Expense]
    func createExpense(_ expense: Expense) async throws -> Expense
    func updateExpense(_ expense: Expense) async throws -> Expense
    func deleteExpense(withId id: UUID) async throws
}