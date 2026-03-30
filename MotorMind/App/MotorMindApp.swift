import Foundation
import SwiftUI

@main
struct MotorMindApp: App {
    @State private var router: AppRouter
    @State private var authSessionStore: MockAuthSessionStore
    @State private var authService: MockAuthService

    init() {
        self.init(environment: .launch())
    }

    init(environment: AppEnvironment = .live(), userDefaults: UserDefaults = .standard) {
        let store = MockAuthSessionStore(userDefaults: Self.userDefaults(for: environment, fallback: userDefaults))

        switch environment.authLaunchMode {
        case .restorePersisted:
            break
        case .clearPersisted:
            store.clearSession()
        case .seed(let session):
            store.currentSession = session
        }

        _router = State(initialValue: AppRouter())
        _authSessionStore = State(initialValue: store)
        _authService = State(initialValue: MockAuthService(sessionStore: store))
    }

    private static func userDefaults(for environment: AppEnvironment, fallback: UserDefaults) -> UserDefaults {
        guard let suiteName = environment.authPersistenceSuiteName,
              let suiteDefaults = UserDefaults(suiteName: suiteName) else {
            return fallback
        }

        return suiteDefaults
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(
                router: router,
                authSessionStore: authSessionStore,
                authService: authService
            )
        }
    }
}
