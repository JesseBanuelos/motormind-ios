enum ScannerConnectionState: Equatable, Sendable {
    case disconnected
    case connecting
    case connected
}

enum ScannerTransportError: Error, Equatable, Sendable {
    case connectionFailed
    case disconnected
}

struct ScannerRetryPolicy: Equatable, Sendable {
    let maximumAttempts: Int
    let retryDelay: Double?

    static let none = Self(maximumAttempts: 1, retryDelay: nil)

    init(maximumAttempts: Int, retryDelay: Double? = nil) {
        self.maximumAttempts = maximumAttempts
        self.retryDelay = retryDelay
    }
}

@MainActor
protocol ScannerTransport: Sendable {
    var connectionState: ScannerConnectionState { get }

    func connect(timeout: Double?, retryPolicy: ScannerRetryPolicy) async throws
    func disconnect() async throws
    func configure(profile: ScannerProfile?) async
}
