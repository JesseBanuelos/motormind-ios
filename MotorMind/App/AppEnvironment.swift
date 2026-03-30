import Foundation

struct AppEnvironment: Equatable {
    enum AuthLaunchMode: Equatable {
        case restorePersisted
        case clearPersisted
        case seed(AuthSession)
    }

    var authLaunchMode: AuthLaunchMode
    var authPersistenceSuiteName: String?

    static var previewSignedOut: Self {
        Self(authLaunchMode: .clearPersisted, authPersistenceSuiteName: nil)
    }

    static var previewSignedIn: Self {
        Self(authLaunchMode: .seed(.sample), authPersistenceSuiteName: nil)
    }

    static func live() -> Self {
        Self(authLaunchMode: .restorePersisted, authPersistenceSuiteName: nil)
    }

    func withAuthPersistenceSuiteName(_ suiteName: String?) -> Self {
        Self(authLaunchMode: authLaunchMode, authPersistenceSuiteName: suiteName)
    }

    static func launch(
        from arguments: [String] = ProcessInfo.processInfo.arguments,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Self {
        let suiteName = environment["MOTOR_MIND_AUTH_PERSISTENCE_SUITE"]
            ?? value(for: "-MotorMindAuthPersistenceSuite", in: arguments)

        let modeValue = value(for: "-MotorMindAuthState", in: arguments)

        let base: Self
        switch modeValue {
        case "signedIn":
            base = .previewSignedIn
        case "signedOut":
            base = .previewSignedOut
        default:
            base = .live()
        }

        return base.withAuthPersistenceSuiteName(suiteName)
    }

    private static func value(for flag: String, in arguments: [String]) -> String? {
        guard let flagIndex = arguments.firstIndex(of: flag) else {
            return nil
        }

        let valueIndex = arguments.index(after: flagIndex)
        guard arguments.indices.contains(valueIndex) else {
            return nil
        }

        return arguments[valueIndex]
    }
}
