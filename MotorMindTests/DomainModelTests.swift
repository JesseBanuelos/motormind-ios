import Testing
@testable import MotorMind

private extension Vehicle {
    static let sampleCamry = Vehicle(id: "vehicle-camry", year: 2020, make: "Toyota", model: "Camry")
}

private extension DiagnosticCode {
    static let sampleStopAndInspect = DiagnosticCode(
        code: "P0300",
        summary: "Random/multiple cylinder misfire detected",
        urgency: .stopAndInspect
    )

    static let sampleSoon = DiagnosticCode(
        code: "P0420",
        summary: "Catalyst system efficiency below threshold",
        urgency: .soon
    )

    static let sampleMonitor = DiagnosticCode(
        code: "P0455",
        summary: "Evaporative emission leak detected",
        urgency: .monitor
    )
}

private extension ScanSession {
    static let sampleMixedUrgency = ScanSession(
        id: "scan-mixed-urgency",
        vehicleID: Vehicle.sampleCamry.id,
        codes: [
            .sampleMonitor,
            .sampleSoon,
            .sampleStopAndInspect
        ]
    )
}

@Test func scanSessionKeepsStoredCodesOrder() {
    let session = ScanSession.sampleMixedUrgency
    #expect(session.codes.map(\.code) == ["P0455", "P0420", "P0300"])
}

@Test func vehicleDisplayNameUsesYearMakeModel() {
    let vehicle = Vehicle(id: "1", year: 2020, make: "Toyota", model: "Camry")
    #expect(vehicle.displayName == "2020 Toyota Camry")
}

@Test func scanSessionProvidesUrgencyOrderedViewWithoutMutatingStoredCodes() {
    let session = ScanSession.sampleMixedUrgency

    #expect(session.codes.map(\.code) == ["P0455", "P0420", "P0300"])
    #expect(session.codesByUrgency.map(\.code) == ["P0300", "P0420", "P0455"])
}

@Test func scanRepositoryUsesVehicleSelector() async throws {
    struct FakeScanRepository: ScanRepository {
        let session: ScanSession?

        func loadLatest(for vehicleID: String) async throws -> ScanSession? {
            #expect(vehicleID == Vehicle.sampleCamry.id)
            return session
        }
    }

    let repository = FakeScanRepository(session: .sampleMixedUrgency)
    let loaded = try await repository.loadLatest(for: Vehicle.sampleCamry.id)
    #expect(loaded?.id == ScanSession.sampleMixedUrgency.id)
}

@Test func diagnosticCodeDefaultsIdentifierToCode() {
    let code = DiagnosticCode(code: "P0133", summary: "O2 sensor slow response", urgency: .soon)
    #expect(code.id == "P0133")
}
