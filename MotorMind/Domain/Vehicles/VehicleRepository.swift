protocol VehicleRepository: Sendable {
    func load() async throws -> [Vehicle]
}
