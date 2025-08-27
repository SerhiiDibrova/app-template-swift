package com.example.app

/*
Notes:
- This is a stub data source with hard-coded mappings intended for replacement with a real API call in the future.
- The getRole signature remains unchanged to preserve the UI flow.
- The data source is injectable to improve testability; defaults to an in-memory implementation when not provided.
- An asynchronous variant can be added later without changing the UI layer.
- Role is modeled as an enum to reduce string literals and minimize typos; the public getRole method returns the string representation of the role.
*/

import Foundation

public final class UsersRepo {

    public enum Role: String {
        case Admin = "Admin"
        case Cashier = "Cashier"
        case Salesman = "Salesman"
    }

    public protocol DataSource {
        func role(forUserId userId: String, password: String) -> Role?
    }

    private let dataSource: DataSource

    public init(dataSource: DataSource? = nil) {
        if let ds = dataSource {
            self.dataSource = ds
        } else {
            self.dataSource = InMemoryDataSource()
        }
    }

    public func getRole(userId: String, password: String) -> String? {
        return dataSource.role(forUserId: userId, password: password)?.rawValue
    }

    private struct InMemoryDataSource: DataSource {
        private let credentials: [(userId: String, password: String, role: Role)] = [
            (userId: "admin", password: "admin", role: .Admin),
            (userId: "cashier", password: "cashier", role: .Cashier),
            (userId: "sales", password: "sales", role: .Salesman)
        ]

        func role(forUserId userId: String, password: String) -> Role? {
            for item in credentials {
                if item.userId == userId && item.password == password {
                    return item.role
                }
            }
            return nil
        }
    }
}