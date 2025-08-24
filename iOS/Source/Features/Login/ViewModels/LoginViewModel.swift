import Foundation
import Combine
import UIKit

public final class LoginViewModel: ObservableObject {
    @Published public var username: String = ""
    @Published public var password: String = ""
    @Published public var rememberMe: Bool = false
    @Published public var isLoading: Bool = false
    @Published public var statusMessage: String?
    @Published public var statusColor: UIColor = .label

    private let loginMapper: LoginMapper
    private let authService: AuthService
    private let sessionManager: SessionManager
    private let coordinator: LoginCoordinator

    private var loginTask: Task<Void, Never>?

    public init(loginMapper: LoginMapper,
                authService: AuthService,
                sessionManager: SessionManager,
                coordinator: LoginCoordinator) {
        self.loginMapper = loginMapper
        self.authService = authService
        self.sessionManager = sessionManager
        self.coordinator = coordinator
    }

    public func login() {
        loginTask?.cancel()

        let trimmedUsername = username.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)

        if trimmedUsername.isEmpty {
            statusMessage = NSLocalizedString("Username is required", comment: "")
            statusColor = .red
            coordinator.focusField(.username)
            return
        }

        if trimmedPassword.isEmpty {
            statusMessage = NSLocalizedString("Password is required", comment: "")
            statusColor = .red
            coordinator.focusField(.password)
            return
        }

        if password.trimmingCharacters(in: .whitespacesAndNewlines).count > 0 && trimmedPassword.count < 8 {
            statusMessage = NSLocalizedString("Password is short. Consider using at least 8 characters.", comment: "")
            statusColor = .orange
        } else {
            statusMessage = nil
        }

        let dto = loginMapper.mapToDto(username: trimmedUsername, password: trimmedPassword, rememberMe: rememberMe)

        loginTask = Task {
            await MainActor.run { self.isLoading = true }
            defer {
                // Ensure loading state is cleared if task ends unexpectedly
                if !Task.isCancelled {
                    await MainActor.run { self.isLoading = false }
                }
            }

            do {
                if Task.isCancelled { return }
                let authResult = try await authService.login(dto: dto)

                if Task.isCancelled { return }

                let session = loginMapper.mapToSession(userId: authResult.userId, dto: dto, token: authResult.token)

                do {
                    try await sessionManager.saveSession(session, rememberMe: rememberMe)
                } catch {
                    await MainActor.run {
                        self.isLoading = false
                        self.password = ""
                        self.statusMessage = NSLocalizedString("Failed to save session. Please try again.", comment: "")
                        self.statusColor = .red
                        self.coordinator.focusField(.username)
                    }
                    return
                }

                await MainActor.run {
                    self.isLoading = false
                    self.password = ""
                    self.statusMessage = NSLocalizedString("Login successful", comment: "")
                    self.statusColor = .green
                    self.coordinator.didLoginSuccessfully(session: session)
                }
            } catch {
                // Distinguish error types where possible
                let errorDesc = error.localizedDescription.lowercased()

                if errorDesc.contains("invalid") || errorDesc.contains("credential") || errorDesc.contains("unauthorized") {
                    await MainActor.run {
                        self.isLoading = false
                        self.password = ""
                        self.statusMessage = NSLocalizedString("Invalid credentials. Please check your username and password.", comment: "")
                        self.statusColor = .red
                        self.coordinator.focusField(.password)
                    }
                } else if (error as NSError).domain == NSURLErrorDomain {
                    await MainActor.run {
                        self.isLoading = false
                        self.password = ""
                        self.statusMessage = NSLocalizedString("Network error. Please check your connection and try again.", comment: "")
                        self.statusColor = .red
                        self.coordinator.focusField(.username)
                    }
                } else if error is CancellationError {
                    // Task was cancelled; do nothing
                } else {
                    await MainActor.run {
                        self.isLoading = false
                        self.password = ""
                        self.statusMessage = NSLocalizedString("An unexpected error occurred. Please try again later.", comment: "")
                        self.statusColor = .red
                        self.coordinator.focusField(.username)
                    }
                }
            }
        }
    }

    deinit {
        loginTask?.cancel()
    }
}