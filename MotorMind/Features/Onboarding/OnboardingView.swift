import SwiftUI

struct OnboardingView: View {
    let onContinue: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 12) {
                    Image(systemName: "car.fill")
                        .font(.system(size: 44, weight: .semibold))
                        .foregroundStyle(.tint)

                    Text("MotorMind")
                        .font(.largeTitle.bold())

                    Text("Understand what your car needs before a small issue becomes a costly repair.")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    onboardingPoint(
                        title: "Clear guidance",
                        detail: "See plain-English explanations for diagnostic codes and next steps."
                    )

                    onboardingPoint(
                        title: "Driver-first tracking",
                        detail: "Keep scans, recommendations, and vehicle history together in one place."
                    )

                    onboardingPoint(
                        title: "Trusted account access",
                        detail: "Sign in to pick up your saved garage on any supported device."
                    )
                }

                Button("Continue to sign in", action: onContinue)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityIdentifier("onboarding.continue")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
        .background(.background)
    }

    private func onboardingPoint(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
            Text(detail)
                .foregroundStyle(.secondary)
        }
    }
}
