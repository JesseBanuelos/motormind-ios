import Testing
@testable import MotorMind

private extension Vehicle {
    static let sampleCamry = Vehicle(
        id: "vehicle-camry",
        year: 2020,
        make: "Toyota",
        model: "Camry"
    )

    static let sampleCivic = Vehicle(
        id: "vehicle-civic",
        year: 2018,
        make: "Honda",
        model: "Civic"
    )
}

private enum TestRepositoryError: Error, Equatable {
    case unavailable
    case saveFailed
}

@MainActor
private final class FlakyVehicleRepository: VehicleRepository {
    private var loadResults: [Result<[Vehicle], TestRepositoryError>]
    private var savedVehicles: [Vehicle] = []

    init(loadResults: [Result<[Vehicle], TestRepositoryError>], savedVehicles: [Vehicle] = []) {
        self.loadResults = loadResults
        self.savedVehicles = savedVehicles
    }

    func load() async throws -> [Vehicle] {
        guard !loadResults.isEmpty else {
            return savedVehicles
        }

        let next = loadResults.removeFirst()
        switch next {
        case .success(let vehicles):
            savedVehicles = vehicles
            return vehicles
        case .failure(let error):
            throw error
        }
    }

    func save(_ vehicle: Vehicle) async throws {
        savedVehicles.append(vehicle)
    }
}

@MainActor
private final class FailingSaveVehicleRepository: VehicleRepository {
    private(set) var loadCount = 0
    private(set) var savedVehicles: [Vehicle]

    init(vehicles: [Vehicle] = []) {
        self.savedVehicles = vehicles
    }

    func load() async throws -> [Vehicle] {
        loadCount += 1
        return savedVehicles
    }

    func save(_ vehicle: Vehicle) async throws {
        _ = vehicle
        throw TestRepositoryError.saveFailed
    }
}

@MainActor
@Test func garageLoadsVehiclesFromRepository() async throws {
    let repo = MockVehicleRepository(vehicles: [.sampleCamry])
    let viewModel = GarageViewModel(vehicleRepository: repo)

    await viewModel.load()

    #expect(viewModel.vehicles.count == 1)
    #expect(viewModel.vehicles.first == .sampleCamry)
}

@MainActor
@Test func garageRetriesLoadAfterInitialFailure() async throws {
    let repo = FlakyVehicleRepository(
        loadResults: [
            .failure(.unavailable),
            .success([.sampleCamry])
        ]
    )
    let viewModel = GarageViewModel(vehicleRepository: repo)

    await viewModel.load()

    #expect(viewModel.vehicles.isEmpty)
    #expect(viewModel.errorMessage == "We could not load your garage right now. Try again.")
    #expect(viewModel.showsEmptyState == false)

    await viewModel.load()

    #expect(viewModel.vehicles == [.sampleCamry])
    #expect(viewModel.errorMessage == nil)
    #expect(viewModel.showsEmptyState == false)
}

@MainActor
@Test func garageShowsEmptyStateWhenRepositoryReturnsNoVehicles() async throws {
    let repo = MockVehicleRepository(vehicles: [])
    let viewModel = GarageViewModel(vehicleRepository: repo)

    await viewModel.load()

    #expect(viewModel.vehicles.isEmpty)
    #expect(viewModel.showsEmptyState)
}

@MainActor
@Test func garageSaveFailureDoesNotMutateVehicles() async throws {
    let repo = FailingSaveVehicleRepository(vehicles: [.sampleCamry])
    let viewModel = GarageViewModel(vehicleRepository: repo)

    await viewModel.load()
    try? await viewModel.addVehicle(year: 2018, make: "Honda", model: "Civic")

    #expect(viewModel.vehicles == [.sampleCamry])
    #expect(viewModel.errorMessage == "We could not save that vehicle right now. Try again.")
}

@MainActor
@Test func garageAddsVehicleToRepositoryAndList() async throws {
    let repo = MockVehicleRepository(vehicles: [.sampleCamry])
    let viewModel = GarageViewModel(vehicleRepository: repo)

    await viewModel.load()
    try await viewModel.addVehicle(year: 2018, make: "Honda", model: "Civic")

    #expect(viewModel.vehicles.count == 2)
    #expect(viewModel.vehicles.contains(.sampleCivic))

    let persistedVehicles = try await repo.load()
    #expect(persistedVehicles.count == 2)
    #expect(persistedVehicles.contains(.sampleCivic))
}

@MainActor
@Test func addVehicleFormKeepsInputAndErrorOnFailedSave() async throws {
    let form = AddVehicleFormModel()
    form.year = "2018"
    form.make = "Honda"
    form.model = "Civic"

    var attempts = 0
    let shouldDismiss = await form.submit { _, _, _ in
        attempts += 1
        throw TestRepositoryError.saveFailed
    }

    #expect(attempts == 1)
    #expect(shouldDismiss == false)
    #expect(form.errorMessage == "We could not save that vehicle right now. Try again.")
    #expect(form.year == "2018")
    #expect(form.make == "Honda")
    #expect(form.model == "Civic")
}

@MainActor
@Test func addVehicleFormSignalsDismissalAfterSuccessfulSave() async throws {
    let form = AddVehicleFormModel()
    form.year = "2018"
    form.make = "Honda"
    form.model = "Civic"

    let shouldDismiss = await form.submit { _, _, _ in
        return
    }

    #expect(shouldDismiss == true)
    #expect(form.errorMessage == nil)
}
