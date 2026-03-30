import SwiftUI

@main
struct MotorMindApp: App {
    @State private var environment: AppEnvironment

    init() {
        self.init(environment: .live())
    }

    init(environment: AppEnvironment = .live()) {
        _environment = State(initialValue: environment)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(router: AppRouter(environment: environment))
        }
    }
}
