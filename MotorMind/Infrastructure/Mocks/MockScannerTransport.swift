enum MockScannerTransportError: Error, Equatable, Sendable {
    case connectionFailed
    case disconnectFailed
}

@MainActor
final class MockScannerTransport: ScannerTransport {
    enum ScriptedResponse: Equatable, Sendable {
        case connectSuccess
        case connectFailure
        case disconnectSuccess
        case disconnectFailure
    }

    private var scriptedResponses: [ScriptedResponse]

    var connectionState: ScannerConnectionState = .disconnected
    private(set) var configuredProfile: ScannerProfile?
    private(set) var connectCallCount = 0
    private(set) var disconnectCallCount = 0
    private(set) var disconnectFailureCount = 0

    init(scriptedResponses: [ScriptedResponse] = []) {
        self.scriptedResponses = scriptedResponses
    }

    func connect(timeout _: Double?, retryPolicy _: ScannerRetryPolicy) async throws {
        connectCallCount += 1
        connectionState = .connecting

        switch consumeResponse(fallback: .connectSuccess) {
        case .connectSuccess:
            connectionState = .connected
        case .connectFailure:
            connectionState = .disconnected
            throw MockScannerTransportError.connectionFailed
        case .disconnectSuccess, .disconnectFailure:
            connectionState = .disconnected
            throw MockScannerTransportError.connectionFailed
        }
    }

    func disconnect() async throws {
        disconnectCallCount += 1

        switch consumeResponse(fallback: .disconnectSuccess) {
        case .disconnectSuccess:
            connectionState = .disconnected
        case .disconnectFailure:
            disconnectFailureCount += 1
            connectionState = .disconnected
            throw MockScannerTransportError.disconnectFailed
        case .connectSuccess, .connectFailure:
            connectionState = .disconnected
        }
    }

    func configure(profile: ScannerProfile?) async {
        configuredProfile = profile
    }

    private func consumeResponse(fallback: ScriptedResponse) -> ScriptedResponse {
        guard !scriptedResponses.isEmpty else {
            return fallback
        }

        return scriptedResponses.removeFirst()
    }
}
