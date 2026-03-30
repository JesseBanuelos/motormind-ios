import Foundation

@MainActor
final class MockVehicleRepository: VehicleRepository {
    private var storedVehicles: [Vehicle]

    init(vehicles: [Vehicle] = []) {
        self.storedVehicles = vehicles
    }

    func load() async throws -> [Vehicle] {
        storedVehicles
    }

    func save(_ vehicle: Vehicle) async throws {
        storedVehicles.append(vehicle)
    }
}
