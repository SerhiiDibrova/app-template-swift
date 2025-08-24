import Foundation

public final class InMemoryExpenseRepo: ExpenseRepoProtocol {
    private var expenses: [Expense] = []
    private let isolationQueue = DispatchQueue(label: "InMemoryExpenseRepo.isolationQueue", attributes: .concurrent)
    private let seedAnchorDate: Date?

    private var zeroUUID: UUID {
        UUID(uuidString: "00000000-0000-0000-0000-000000000000")!
    }

    public init(seedAnchorDate: Date? = nil) {
        self.seedAnchorDate = seedAnchorDate
        seedSampleExpenses()
    }

    // Create
    public func addExpense(_ expense: Expense) -> Expense {
        var newExpense = expense
        if newExpense.id == zeroUUID {
            newExpense.id = UUID()
        }

        var addedExpense = newExpense
        isolationQueue.sync(flags: .barrier) {
            if let existingIndex = self.expenses.firstIndex(where: { $0.id == newExpense.id }) {
                addedExpense = self.expenses[existingIndex]
            } else {
                self.expenses.append(newExpense)
                addedExpense = newExpense
            }
        }
        return addedExpense
    }

    // Read
    public func getAllExpenses() -> [Expense] {
        return isolationQueue.sync {
            self.expenses
        }
    }

    public func getExpense(byId id: UUID) -> Expense? {
        return isolationQueue.sync {
            self.expenses.first { $0.id == id }
        }
    }

    // Update
    public func updateExpense(_ expense: Expense) -> Expense? {
        return isolationQueue.sync(flags: .barrier) {
            guard let index = self.expenses.firstIndex(where: { $0.id == expense.id }) else { return nil }
            self.expenses[index] = expense
            return expense
        }
    }

    // Delete
    public func deleteExpense(byId id: UUID) -> Bool {
        return isolationQueue.sync(flags: .barrier) {
            guard let index = self.expenses.firstIndex(where: { $0.id == id }) else { return false }
            self.expenses.remove(at: index)
            return true
        }
    }

    // KPI: total expenses for a given period
    public func totalExpenses(for period: DateInterval) -> Double {
        return isolationQueue.sync {
            expenses.filter { period.contains($0.date) }.reduce(0.0) { $0 + $1.amount }
        }
    }

    // Test support
    public func resetData() {
        seedSampleExpenses()
    }

    // Seeding sample data for KPI demonstration
    private func seedSampleExpenses() {
        let anchorDate: Date
        if let anchor = seedAnchorDate {
            anchorDate = anchor
        } else {
            var components = DateComponents()
            components.year = 2023
            components.month = 1
            components.day = 15
            components.hour = 9
            components.minute = 0
            components.second = 0
            anchorDate = Calendar.current.date(from: components)!
        }

        let cal = Calendar.current
        let e1Date = cal.date(byAdding: .day, value: -2, to: anchorDate)!
        let e2Date = cal.date(byAdding: .day, value: -5, to: anchorDate)!
        let e3Date = cal.date(byAdding: .day, value: -1, to: anchorDate)!

        let e1Id = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
        let e2Id = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
        let e3Id = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

        let e1 = Expense(id: e1Id, amount: 12.50, date: e1Date, category: "Food", note: "Lunch")
        let e2 = Expense(id: e2Id, amount: 40.00, date: e2Date, category: "Transport", note: "Gas")
        let e3 = Expense(id: e3Id, amount: 75.00, date: e3Date, category: "Utilities", note: "Internet")

        isolationQueue.sync(flags: .barrier) {
            self.expenses = [e1, e2, e3]
        }
    }
}