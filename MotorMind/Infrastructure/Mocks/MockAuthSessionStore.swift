import Foundation
import Observation

@Observable
final class MockAuthSessionStore {
    private static let persistenceKey = "MotorMind.MockAuthSession"

    private let userDefaults: UserDefaults
    var currentSession: AuthSession? {
        didSet {
            persist()
        }
    }

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        currentSession = Self.loadSession(from: userDefaults)
    }

    func clearSession() {
        currentSession = nil
    }

    func seedSession(_ session: AuthSession?) {
        currentSession = session
    }

    private static func loadSession(from userDefaults: UserDefaults) -> AuthSession? {
        guard let data = userDefaults.data(forKey: persistenceKey) else {
            return nil
        }

        return try? JSONDecoder().decode(AuthSession.self, from: data)
    }

    private func persist() {
        guard let currentSession else {
            userDefaults.removeObject(forKey: Self.persistenceKey)
            return
        }

        let data = try? JSONEncoder().encode(currentSession)
        userDefaults.set(data, forKey: Self.persistenceKey)
    }
}
