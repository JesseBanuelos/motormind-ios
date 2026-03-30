import Foundation
import Testing
@testable import MotorMind

@MainActor
@Test func successfulSignInRoutesToGarage() async throws {
    let defaults = UserDefaults(suiteName: "MotorMind.AuthFlowTests.\(UUID().uuidString)")!
    let sessionStore = MockAuthSessionStore(userDefaults: defaults)
    let auth = MockAuthService(sessionStore: sessionStore, result: .success(.sample))
    let viewModel = AuthViewModel(authService: auth)

    _ = try await viewModel.signIn(email: "test@example.com", password: "pw")

    #expect(viewModel.isAuthenticated)
    #expect(sessionStore.currentSession == .sample)
}

@MainActor
@Test func successfulSignUpRoutesToGarage() async throws {
    let defaults = UserDefaults(suiteName: "MotorMind.AuthFlowTests.\(UUID().uuidString)")!
    let sessionStore = MockAuthSessionStore(userDefaults: defaults)
    let auth = MockAuthService(sessionStore: sessionStore, result: .success(.sample))
    let viewModel = AuthViewModel(authService: auth)

    _ = try await viewModel.signUp(email: "new@example.com", password: "pw")

    #expect(viewModel.isAuthenticated)
    #expect(sessionStore.currentSession == .sample)
}

@MainActor
@Test func mockAuthServicePersistsSignedInSession() async throws {
    let defaults = UserDefaults(suiteName: "MotorMind.AuthFlowTests.\(UUID().uuidString)")!
    let sessionStore = MockAuthSessionStore(userDefaults: defaults)
    let firstAuth = MockAuthService(sessionStore: sessionStore, result: .success(.sample))

    _ = try await firstAuth.signIn(email: "test@example.com", password: "pw")

    let recreatedAuth = MockAuthService(
        sessionStore: MockAuthSessionStore(userDefaults: defaults),
        result: .success(.sample)
    )

    #expect(recreatedAuth.currentSession == .sample)
}

@MainActor
@Test func routerTransitionsFromSignedOutToSignedIn() async throws {
    let defaults = UserDefaults(suiteName: "MotorMind.AuthFlowTests.\(UUID().uuidString)")!
    let sessionStore = MockAuthSessionStore(userDefaults: defaults)
    let router = AppRouter()
    let auth = MockAuthService(sessionStore: sessionStore, result: .success(.sample))

    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .onboarding)

    router.completeOnboarding()
    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .auth)

    _ = try await auth.signIn(email: "test@example.com", password: "pw")
    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .tabs)
}

@MainActor
@Test func onboardingToAuthToTabsUsesSharedSessionState() async throws {
    let defaults = UserDefaults(suiteName: "MotorMind.AuthFlowTests.\(UUID().uuidString)")!
    let sessionStore = MockAuthSessionStore(userDefaults: defaults)
    let router = AppRouter()
    let auth = MockAuthService(sessionStore: sessionStore, result: .success(.sample))
    let viewModel = AuthViewModel(authService: auth)

    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .onboarding)

    router.completeOnboarding()
    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .auth)

    _ = try await viewModel.signIn(email: "driver@example.com", password: "pw")

    #expect(sessionStore.currentSession == .sample)
    #expect(viewModel.isAuthenticated)
    #expect(router.rootDestination(currentSession: sessionStore.currentSession) == .tabs)
}
