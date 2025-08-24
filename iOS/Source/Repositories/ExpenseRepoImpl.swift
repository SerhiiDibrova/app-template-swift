import Foundation

public final class ExpenseRepoImpl: ExpenseRepo {
    private var store: [Expense] = []
    
    private let queue = DispatchQueue(label: "com.example.ExpenseRepoImplQueue", attributes: .concurrent)
    
    public init() {}
    
    public func createExpense(_ expense: Expense) -> Expense {
        var newExpense = expense
        if newExpense.id.isEmpty {
            newExpense.id = UUID().uuidString
        }
        if newExpense.amount < 0 {
            newExpense.amount = 0
        }
        queue.sync(flags: .barrier) {
            self.store.append(newExpense)
        }
        return newExpense
    }
    
    public func getExpense(byId id: String) -> Expense? {
        return queue.sync {
            self.store.first { $0.id == id }
        }
    }
    
    public func updateExpense(_ expense: Expense) -> Expense? {
        var updatedExpense: Expense?
        queue.sync(flags: .barrier) {
            if let index = self.store.firstIndex(where: { $0.id == expense.id }) {
                self.store[index] = expense
                updatedExpense = expense
            }
        }
        return updatedExpense
    }
    
    public func deleteExpense(byId id: String) -> Bool {
        var removed = false
        queue.sync(flags: .barrier) {
            if let index = self.store.firstIndex(where: { $0.id == id }) {
                self.store.remove(at: index)
                removed = true
            }
        }
        return removed
    }
    
    public func listExpenses() -> [Expense] {
        return queue.sync {
            self.store
        }
    }
    
    public func totalExpenses() -> Double {
        return queue.sync {
            self.store.reduce(0.0) { acc, exp in
                acc + exp.amount
            }
        }
    }
    
    public func distributionByCategory() -> [ExpenseCategory: Double] {
        return queue.sync {
            var distribution: [ExpenseCategory: Double] = [:]
            for expense in self.store {
                distribution[expense.category, default: 0.0] += expense.amount
            }
            return distribution
        }
    }
    
    public func countExpenses() -> Int {
        return queue.sync { self.store.count }
    }
    
    public func averageExpense() -> Double {
        return queue.sync {
            guard !self.store.isEmpty else { return 0.0 }
            let total = self.store.reduce(0.0) { $0 + $1.amount }
            return total / Double(self.store.count)
        }
    }
    
    public func filterExpenses(byCategory category: ExpenseCategory? = nil, startDate: Date? = nil, endDate: Date? = nil) -> [Expense] {
        return queue.sync {
            self.store.filter { exp in
                let matchesCategory = category == nil || exp.category == category!
                let matchesStart = startDate == nil || exp.date >= startDate!
                let matchesEnd = endDate == nil || exp.date <= endDate!
                return matchesCategory && matchesStart && matchesEnd
            }
        }
    }
    
    public func filterExpenses(inDateRange startDate: Date? = nil, endDate: Date? = nil) -> [Expense] {
        return filterExpenses(byCategory: nil, startDate: startDate, endDate: endDate)
    }
}