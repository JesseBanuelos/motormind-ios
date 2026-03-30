import SwiftUI

struct RootTabView: View {
    let router: AppRouter

    var body: some View {
        switch router.rootDestination {
        case .onboarding:
            onboardingView
        case .tabs:
            signedInTabs
        }
    }

    private var onboardingView: some View {
        VStack(spacing: 16) {
            Image(systemName: "car.fill")
                .font(.system(size: 48, weight: .semibold))
                .foregroundStyle(.tint)

            Text("MotorMind")
                .font(.largeTitle.bold())

            Text("Understand your car in plain English.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding()
    }

    private var signedInTabs: some View {
        TabView {
            placeholderTab(title: "Garage", systemImage: "car.fill")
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
