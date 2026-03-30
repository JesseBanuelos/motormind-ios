import Foundation
import Observation

@MainActor
@Observable
final class GarageViewModel {
    private let vehicleRepository: any VehicleRepository
    private var didSuccessfullyLoadVehicles = false

    var vehicles: [Vehicle] = []
    var isLoading = false
    var errorMessage: String?

    init(vehicleRepository: any VehicleRepository) {
        self.vehicleRepository = vehicleRepository
    }

    var showsEmptyState: Bool {
        didSuccessfullyLoadVehicles && vehicles.isEmpty && !isLoading
    }

    var vehicleCountTitle: String {
        switch vehicles.count {
        case 1:
            return "1 saved vehicle"
        default:
            return "\(vehicles.count) saved vehicles"
        }
    }

    func load() async {
        guard !isLoading else {
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            vehicles = try await vehicleRepository.load()
            didSuccessfullyLoadVehicles = true
            errorMessage = nil
        } catch {
            errorMessage = "We could not load your garage right now. Try again."
        }
    }

    func addVehicle(year: Int, make: String, model: String) async throws {
        let vehicle = Vehicle(
            id: UUID().uuidString,
            year: year,
            make: make,
            model: model
        )

        do {
            try await vehicleRepository.save(vehicle)
            vehicles.append(vehicle)
            didSuccessfullyLoadVehicles = true
            errorMessage = nil
        } catch {
            errorMessage = "We could not save that vehicle right now. Try again."
            throw error
        }
    }
}
