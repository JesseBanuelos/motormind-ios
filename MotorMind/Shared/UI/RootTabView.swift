import Observation
import SwiftUI

struct RootTabView: View {
    @Bindable var router: AppRouter
    @Bindable var authSessionStore: MockAuthSessionStore
    let authService: MockAuthService
    @State private var vehicleRepository = MockVehicleRepository()

    var body: some View {
        switch router.rootDestination(currentSession: authSessionStore.currentSession) {
        case .onboarding:
            OnboardingView {
                router.completeOnboarding()
            }
        case .auth:
            AuthView(authService: authService)
        case .tabs:
            signedInTabs
        }
    }

    private var signedInTabs: some View {
        TabView {
            GarageView(vehicleRepository: vehicleRepository)
                .tabItem {
                    Label("Garage", systemImage: "car.fill")
                }

            placeholderTab(title: "History", systemImage: "clock.arrow.circlepath")
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }

            placeholderTab(title: "Profile", systemImage: "person.crop.circle")
                .tabItem {
                    Label("Profile", systemImage: "person.crop.circle")
                }
        }
    }

    private func placeholderTab(title: String, systemImage: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 36, weight: .semibold))
            Text(title)
                .font(.title2.bold())
            Text("Coming soon.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
