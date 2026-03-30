protocol ScannerProfileDetecting: Sendable {
    func detectProfile(for transport: any ScannerTransport) async throws -> ScannerProfile?
}

struct ScannerProfileDetector: ScannerProfileDetecting, Sendable {
    private let profile: ScannerProfile?

    init(profile: ScannerProfile? = .genericOBDII) {
        self.profile = profile
    }

    func detectProfile(for _: any ScannerTransport) async throws -> ScannerProfile? {
        profile
    }

    static let `default` = Self()
}
