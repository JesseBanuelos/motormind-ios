import Foundation
import Testing
@testable import MotorMind

@MainActor
@Test func appEnvironmentLaunchParsesSignedOutOverrideWithSuite() {
    let suite = "MotorMind.AppLaunchTests.\(UUID().uuidString)"
    let environment = AppEnvironment.launch(
        from: [
            "MotorMind",
            "-MotorMindAuthState",
            "signedOut",
            "-MotorMindAuthPersistenceSuite",
            suite
        ],
        environment: [:]
    )

    #expect(environment.authLaunchMode == .clearPersisted)
    #expect(environment.authPersistenceSuiteName == suite)
}

@MainActor
@Test func appEnvironmentLaunchPrefersEnvironmentSuiteOverArgumentSuite() {
    let argumentSuite = "MotorMind.AppLaunchTests.argument.\(UUID().uuidString)"
    let environmentSuite = "MotorMind.AppLaunchTests.environment.\(UUID().uuidString)"
    let environment = AppEnvironment.launch(
        from: [
            "MotorMind",
            "-MotorMindAuthState",
            "signedIn",
            "-MotorMindAuthPersistenceSuite",
            argumentSuite
        ],
        environment: [
            "MOTOR_MIND_AUTH_PERSISTENCE_SUITE": environmentSuite
        ]
    )

    #expect(environment.authLaunchMode == .seed(.sample))
    #expect(environment.authPersistenceSuiteName == environmentSuite)
}

@MainActor
@Test func appEnvironmentLaunchParsesSignedInSeedWithSuite() {
    let suite = "MotorMind.AppLaunchTests.\(UUID().uuidString)"
    let environment = AppEnvironment.launch(
        from: [
            "MotorMind",
            "-MotorMindAuthState",
            "signedIn",
            "-MotorMindAuthPersistenceSuite",
            suite
        ],
        environment: [:]
    )

    #expect(environment.authLaunchMode == .seed(.sample))
    #expect(environment.authPersistenceSuiteName == suite)
}

@MainActor
@Test func signedInLaunchWritesOnlyToProvidedSuiteAndLeavesStandardUntouched() {
    let suite = "MotorMind.AppLaunchTests.\(UUID().uuidString)"
    let suiteDefaults = UserDefaults(suiteName: suite)!
    let standardDefaults = UserDefaults.standard

    let suiteStore = MockAuthSessionStore(userDefaults: suiteDefaults)
    suiteStore.clearSession()
    defer { suiteStore.clearSession() }

    let standardStore = MockAuthSessionStore(userDefaults: standardDefaults)
    standardStore.clearSession()
    defer { standardStore.clearSession() }

    _ = MotorMindApp(environment: .previewSignedIn.withAuthPersistenceSuiteName(suite))

    let restoredSuiteStore = MockAuthSessionStore(userDefaults: suiteDefaults)
    let restoredStandardStore = MockAuthSessionStore(userDefaults: standardDefaults)

    #expect(restoredSuiteStore.currentSession == .sample)
    #expect(restoredStandardStore.currentSession == nil)
}

@MainActor
@Test func previewSignedOutLaunchClearsOnlyItsIsolatedSuite() {
    let suite = "MotorMind.AppLaunchTests.\(UUID().uuidString)"
    let suiteDefaults = UserDefaults(suiteName: suite)!
    let standardStore = MockAuthSessionStore(userDefaults: .standard)
    standardStore.seedSession(.sample)
    defer { standardStore.clearSession() }

    let seededStore = MockAuthSessionStore(userDefaults: suiteDefaults)
    seededStore.seedSession(.sample)

    _ = MotorMindApp(environment: .previewSignedOut.withAuthPersistenceSuiteName(suite))

    let restoredSuiteStore = MockAuthSessionStore(userDefaults: suiteDefaults)
    let restoredStandardStore = MockAuthSessionStore(userDefaults: .standard)

    #expect(restoredSuiteStore.currentSession == nil)
    #expect(restoredStandardStore.currentSession == .sample)
}

@MainActor
@Test func liveLaunchRestoresPersistedSessionFromStandardDefaults() {
    let standardStore = MockAuthSessionStore(userDefaults: .standard)
    standardStore.seedSession(.sample)
    defer { standardStore.clearSession() }

    _ = MotorMindApp(environment: .live())

    let restoredStore = MockAuthSessionStore(userDefaults: .standard)
    let router = AppRouter()
    #expect(restoredStore.currentSession == .sample)
    #expect(router.rootDestination(currentSession: restoredStore.currentSession) == .tabs)
}
