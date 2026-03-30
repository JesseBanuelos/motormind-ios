import Observation
import SwiftUI

struct AuthView: View {
    @State private var viewModel: AuthViewModel

    init(authService: AuthServicing) {
        _viewModel = State(initialValue: AuthViewModel(authService: authService))
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(viewModel.title)
                        .font(.largeTitle.bold())
                    Text("Use the same account to keep your garage and scan history in sync.")
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 14) {
                    TextField("Email", text: $viewModel.email)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .textContentType(.emailAddress)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("auth.email")

                    SecureField("Password", text: $viewModel.password)
                        .textContentType(.password)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityIdentifier("auth.password")
                }

                Button {
                    Task {
                        do {
                            if viewModel.mode == .signIn {
                                _ = try await viewModel.signIn(email: viewModel.email, password: viewModel.password)
                            } else {
                                _ = try await viewModel.signUp(email: viewModel.email, password: viewModel.password)
                            }
                        } catch {
                            // The inline message below is enough for the mock-backed flow.
                        }
                    }
                } label: {
                    if viewModel.isLoading {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(viewModel.primaryButtonTitle)
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(viewModel.email.isEmpty || viewModel.password.isEmpty || viewModel.isLoading)
                .accessibilityIdentifier("auth.primary")

                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.secondary)
                        .font(.footnote)
                        .accessibilityIdentifier("auth.error")
                }

                HStack(spacing: 6) {
                    Text(viewModel.secondaryButtonTitle)
                        .foregroundStyle(.secondary)

                    Button(viewModel.secondaryButtonActionTitle) {
                        viewModel.toggleMode()
                    }
                    .fontWeight(.semibold)
                    .accessibilityIdentifier("auth.toggle")
                }
                .font(.footnote)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(24)
        }
    }
}
