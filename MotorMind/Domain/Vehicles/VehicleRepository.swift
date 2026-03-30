protocol VehicleRepository: Sendable {
    func load() async throws -> [Vehicle]
    func save(_ vehicle: Vehicle) async throws
}
