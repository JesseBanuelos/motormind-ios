protocol ScanRepository: Sendable {
    func loadLatest(for vehicleID: String) async throws -> ScanSession?
}
