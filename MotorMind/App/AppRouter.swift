import Observation

@Observable
final class AppRouter {
    enum RootDestination: Equatable {
        case onboarding
        case auth
        case tabs
    }

    var didCompleteOnboarding = false

    init() {}

    func completeOnboarding() {
        didCompleteOnboarding = true
    }

    func rootDestination(currentSession: AuthSession?) -> RootDestination {
        if currentSession != nil {
            return .tabs
        }

        return didCompleteOnboarding ? .auth : .onboarding
    }
}
