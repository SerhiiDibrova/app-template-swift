import Foundation

public struct UserSession: Equatable, Hashable, Codable {
    public let userId: String
    public let username: String
    public let displayName: String?
    public let roles: [String]
    public let issuedAt: Date
    public let expiresAt: Date?
    public let token: String?

    public init(userId: String, username: String, displayName: String? = nil, roles: [String] = [], issuedAt: Date, expiresAt: Date? = nil, token: String? = nil) {
        self.userId = userId
        self.username = username
        self.displayName = displayName
        self.roles = roles
        self.issuedAt = issuedAt
        self.expiresAt = expiresAt
        self.token = token
    }

    public static func from(response: UserResponse) -> UserSession {
        return UserSession(
            userId: response.userId,
            username: response.username,
            displayName: response.displayName,
            roles: response.roles,
            issuedAt: response.issuedAt,
            expiresAt: response.expiresAt,
            token: response.token
        )
    }
}

public struct UserResponse {
    public let userId: String
    public let username: String
    public let displayName: String?
    public let roles: [String]
    public let issuedAt: Date
    public let expiresAt: Date?
    public let token: String?

    public init(userId: String, username: String, displayName: String? = nil, roles: [String], issuedAt: Date, expiresAt: Date? = nil, token: String? = nil) {
        self.userId = userId
        self.username = username
        self.displayName = displayName
        self.roles = roles
        self.issuedAt = issuedAt
        self.expiresAt = expiresAt
        self.token = token
    }
}

public struct LoginMapper {
    public static func mapToUserSession(from response: UserResponse) -> UserSession {
        return UserSession.from(response: response)
    }
}