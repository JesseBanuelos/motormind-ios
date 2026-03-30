struct AppRouter {
    enum RootDestination: Equatable {
        case onboarding
        case tabs
    }

    let environment: AppEnvironment

    var rootDestination: RootDestination {
        environment.isSignedIn ? .tabs : .onboarding
    }
}
