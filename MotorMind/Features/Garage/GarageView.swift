import Observation
import SwiftUI

struct GarageView: View {
    @State private var viewModel: GarageViewModel
    @State private var isPresentingAddVehicle = false

    init(vehicleRepository: any VehicleRepository) {
        _viewModel = State(initialValue: GarageViewModel(vehicleRepository: vehicleRepository))
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    garageIntro
                    overviewCard

                    if viewModel.isLoading {
                        loadingState
                    } else if viewModel.showsEmptyState {
                        emptyState
                    } else {
                        vehicleList
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding(16)
            }
            .navigationTitle("Garage")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isPresentingAddVehicle = true
                    } label: {
                        Label("Add vehicle", systemImage: "plus")
                    }
                }
            }
            .task {
                await viewModel.load()
            }
            .sheet(isPresented: $isPresentingAddVehicle) {
                AddVehicleView { year, make, model in
                    try await viewModel.addVehicle(year: year, make: make, model: model)
                }
            }
        }
    }

    private var garageIntro: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Garage overview")
                .font(.title2.bold())

            Text("Keep your saved vehicles ready for scans, recalls, and history.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var overviewCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(viewModel.vehicleCountTitle)
                        .font(.title3.bold())

                    Text("Manual entries are stored locally in the mock repository so the garage stays available without a backend.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "square.stack.3d.up.fill")
                    .font(.title2)
                    .foregroundStyle(.orange)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.orange.opacity(0.16),
                            Color.brown.opacity(0.08)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
    }

    private var loadingState: some View {
        HStack(spacing: 10) {
            ProgressView()
            Text("Loading saved vehicles...")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 24)
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "car.fill")
                .font(.title.weight(.semibold))
                .foregroundStyle(.orange)
                .padding(.bottom, 2)

            Text("No vehicles saved yet")
                .font(.headline)

            Text("Add your first vehicle so scans, history, and future recalls can be organized by car.")
                .foregroundStyle(.secondary)

            Button {
                isPresentingAddVehicle = true
            } label: {
                Label("Add your first vehicle", systemImage: "plus")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.background)
                .shadow(color: .black.opacity(0.05), radius: 12, y: 5)
        )
    }

    private var vehicleList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Saved vehicles")
                .font(.headline)

            VStack(spacing: 12) {
                ForEach(viewModel.vehicles) { vehicle in
                    VehicleCardView(vehicle: vehicle)
                }
            }
        }
    }
}
