import Foundation

public struct LoginDto: Codable {
    public let username: String
    public let password: String
    public let rememberMe: Bool

    public init(username: String, password: String, rememberMe: Bool) {
        self.username = username
        self.password = password
        self.rememberMe = rememberMe
    }
}