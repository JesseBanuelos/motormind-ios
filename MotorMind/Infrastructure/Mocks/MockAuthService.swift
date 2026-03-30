import Foundation
import Observation

struct AuthSession: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let email: String

    static let sample = Self(
        id: "session-sample",
        email: "driver@example.com"
    )
}

enum MockAuthError: Error, Equatable {
    case rejected
}

final class MockAuthService: AuthServicing {
    enum Result {
        case success(AuthSession)
        case failure(MockAuthError)
    }

    private let sessionStore: MockAuthSessionStore
    private let result: Result

    init(
        sessionStore: MockAuthSessionStore = MockAuthSessionStore(),
        result: Result = .success(.sample)
    ) {
        self.sessionStore = sessionStore
        self.result = result
    }

    var currentSession: AuthSession? {
        get { sessionStore.currentSession }
        set { sessionStore.currentSession = newValue }
    }

    func signIn(email _: String, password _: String) async throws -> AuthSession {
        try await resolve()
    }

    func signUp(email _: String, password _: String) async throws -> AuthSession {
        try await resolve()
    }

    private func resolve() async throws -> AuthSession {
        switch result {
        case .success(let session):
            currentSession = session
            return session
        case .failure(let error):
            throw error
        }
    }
}
