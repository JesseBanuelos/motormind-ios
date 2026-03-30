import Foundation
import Observation

protocol AuthServicing: AnyObject {
    var currentSession: AuthSession? { get set }

    func signIn(email: String, password: String) async throws -> AuthSession
    func signUp(email: String, password: String) async throws -> AuthSession
}

@MainActor
@Observable
final class AuthViewModel {
    enum Mode: String, Equatable {
        case signIn
        case signUp
    }

    private let authService: AuthServicing

    var email = ""
    var password = ""
    var mode: Mode = .signIn
    var isLoading = false
    var errorMessage: String?

    var isAuthenticated: Bool {
        authService.currentSession != nil
    }

    var title: String {
        mode == .signIn ? "Sign in" : "Create account"
    }

    var primaryButtonTitle: String {
        mode == .signIn ? "Sign in" : "Create account"
    }

    var secondaryButtonTitle: String {
        mode == .signIn ? "Need an account?" : "Already have an account?"
    }

    var secondaryButtonActionTitle: String {
        mode == .signIn ? "Create one" : "Sign in"
    }

    init(authService: AuthServicing) {
        self.authService = authService
    }

    func signIn(email: String, password: String) async throws -> AuthSession {
        try await authenticate(email: email, password: password, mode: .signIn)
    }

    func signUp(email: String, password: String) async throws -> AuthSession {
        try await authenticate(email: email, password: password, mode: .signUp)
    }

    func toggleMode() {
        mode = mode == .signIn ? .signUp : .signIn
        errorMessage = nil
    }

    private func authenticate(
        email: String,
        password: String,
        mode: Mode
    ) async throws -> AuthSession {
        isLoading = true
        defer { isLoading = false }

        do {
            let session: AuthSession

            switch mode {
            case .signIn:
                session = try await authService.signIn(email: email, password: password)
            case .signUp:
                session = try await authService.signUp(email: email, password: password)
            }

            self.email = email
            errorMessage = nil
            return session
        } catch {
            errorMessage = "We could not verify those details. Check them and try again."
            throw error
        }
    }
}
