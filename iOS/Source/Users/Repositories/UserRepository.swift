package com.example.app

import Foundation

public protocol UserRepository {
    func LoadComboUsersName(completion: @escaping ([String]) -> Void)
}

public final class UserRepositoryImpl: UserRepository {
    private let useMock: Bool
    private let apiBaseURL: URL?
    private let notSelectedLabel: String

    public init(useMock: Bool = true, apiBaseURL: URL? = nil, notSelectedLabel: String = "Not Selected") {
        self.useMock = useMock
        self.apiBaseURL = apiBaseURL
        self.notSelectedLabel = notSelectedLabel
    }

    public func LoadComboUsersName(completion: @escaping ([String]) -> Void) {
        if useMock || apiBaseURL == nil {
            completion(mockUserNames())
            return
        }
        fetchUsersFromAPI { [weak self] users in
            guard let self = self else {
                completion([])
                return
            }
            if let users = users {
                let formatted = users.map { self.formatUser($0) }
                completion([self.notSelectedLabel] + formatted)
            } else {
                completion(self.mockUserNames())
            }
        }
    }

    private func mockUserNames() -> [String] {
        let users = [
            ("John", "Doe", "Admin"),
            ("Jane", "Smith", "Sales"),
            ("Alice", "Brown", "User")
        ]
        let formatted = users.map { "\($0.0) \($0.1) - \($0.2)" }
        return [notSelectedLabel] + formatted
    }

    private struct APIUser: Decodable {
        let firstName: String?
        let lastName: String?
        let role: String?

        enum CodingKeys: String, CodingKey {
            case firstName
            case lastName
            case role
        }
    }

    private func fetchUsersFromAPI(completion: @escaping ([APIUser]?) -> Void) {
        guard let base = apiBaseURL else { completion(nil); return }
        let url = base.appendingPathComponent("users")
        var request = URLRequest(url: url)
        request.httpMethod = "GET"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            guard error == nil, let data = data else {
                completion(nil)
                return
            }
            let decoder = JSONDecoder()
            if let users = try? decoder.decode([APIUser].self, from: data) {
                completion(users)
            } else {
                completion(nil)
            }
        }
        task.resume()
    }

    private func formatUser(_ user: APIUser) -> String {
        let first = user.firstName ?? ""
        let last = user.lastName ?? ""
        let role = user.role ?? ""
        let namePart = [first, last].filter { !$0.isEmpty }.joined(separator: " ")
        if namePart.isEmpty {
            return "- \(role)"
        } else {
            return "\(namePart) - \(role)"
        }
    }
}