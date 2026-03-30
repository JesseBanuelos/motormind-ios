import Testing
@testable import MotorMind

@Test func appLaunchShowsSignedOutFlow() {
    let environment = AppEnvironment.previewSignedOut
    let router = AppRouter(environment: environment)
    #expect(router.rootDestination == .onboarding)
}
