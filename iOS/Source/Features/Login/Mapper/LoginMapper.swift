import Foundation

struct LoginDto: CustomStringConvertible {
    let username: String
    let password: String

    var description: String {
        "LoginDto(username: \(username), password: ****)"
    }
}

struct UserProfile {
    let displayName: String?
    let avatarURL: String?
    let roles: [String]?
    let permissions: [String]?
}

struct UserAuth {
    let token: String?
}

struct UserResponse {
    let id: String
    let username: String
    let profile: UserProfile?
    let auth: UserAuth?
}

struct UserSession {
    let userId: String
    let username: String
    let displayName: String?
    let roles: [String]
    let permissions: [String]
    let avatarURL: URL?
    let token: String?
}

struct LoginMapper {
    static func mapToLoginDto(username: String, password: String) -> LoginDto {
        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        return LoginDto(username: trimmedUsername, password: password)
    }

    static func mapToUserSession(from response: UserResponse) -> UserSession {
        let displayName = response.profile?.displayName ?? response.username
        let avatarURL = URL(string: response.profile?.avatarURL ?? "")
        let roles = response.profile?.roles ?? []
        let permissions = response.profile?.permissions ?? []
        return UserSession(
            userId: response.id,
            username: response.username,
            displayName: displayName,
            roles: roles,
            permissions: permissions,
            avatarURL: avatarURL,
            token: response.auth?.token
        )
    }
}