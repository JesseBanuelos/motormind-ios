import Testing
@testable import MotorMind

@MainActor
@Test func scannerSessionTransitionsToConnected() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess])
    let session = ScannerSession(transport: transport, detector: .default)

    try await session.connect()

    #expect(session.state == .connected)
}

private struct FixedScannerProfileDetector: ScannerProfileDetecting {
    let profile: ScannerProfile?

    func detectProfile(for _: any ScannerTransport) async throws -> ScannerProfile? {
        profile
    }
}

@MainActor
private final class NonReflectiveScannerTransport: ScannerTransport {
    var connectionState: ScannerConnectionState = .disconnected
    private(set) var configuredProfile: ScannerProfile?
    private(set) var disconnectCallCount = 0

    func connect(timeout _: Double?, retryPolicy _: ScannerRetryPolicy) async throws {}

    func disconnect() async throws {
        disconnectCallCount += 1
        connectionState = .disconnected
    }

    func configure(profile: ScannerProfile?) async {
        configuredProfile = profile
    }
}

@MainActor
@Test func scannerSessionAppliesDetectedProfileToTransport() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess])
    let detector = FixedScannerProfileDetector(profile: .genericOBDII)
    let session = ScannerSession(transport: transport, detector: detector)

    try await session.connect()

    #expect(session.profile == .genericOBDII)
    #expect(transport.configuredProfile == .genericOBDII)
}

@MainActor
@Test func scannerSessionDisconnectsToDisconnected() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess])
    let session = ScannerSession(transport: transport, detector: .default)

    try await session.connect()
    try await session.disconnect()

    #expect(session.state == .disconnected)
    #expect(session.profile == nil)
    #expect(transport.configuredProfile == nil)
    #expect(transport.disconnectCallCount == 1)
}

@MainActor
@Test func scannerSessionOwnsStateEvenIfTransportDoesNotMirrorConnectionState() async throws {
    let transport = NonReflectiveScannerTransport()
    let session = ScannerSession(transport: transport, detector: .default)

    try await session.connect()

    #expect(session.state == .connected)
    #expect(transport.connectionState == .disconnected)
}

@MainActor
@Test func scannerSessionClearsStaleProfileAfterConnectFailure() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess, .connectFailure])
    let detector = FixedScannerProfileDetector(profile: .genericOBDII)
    let session = ScannerSession(transport: transport, detector: detector)

    try await session.connect()

    do {
        try await session.connect()
    } catch {
        #expect(transport.connectCallCount == 2)
        #expect(transport.disconnectCallCount == 1)
        #expect(session.state == .disconnected)
        #expect(session.profile == nil)
        #expect(transport.configuredProfile == nil)
        return
    }

    #expect(false)
}

@MainActor
@Test func scannerSessionDisconnectFailureStillClearsSessionState() async throws {
    let transport = MockScannerTransport(scriptedResponses: [.connectSuccess, .disconnectFailure])
    let session = ScannerSession(transport: transport, detector: .default)

    try await session.connect()
    do {
        try await session.disconnect()
        #expect(false)
    } catch {
        #expect(transport.disconnectCallCount == 1)
        #expect(transport.disconnectFailureCount == 1)
        #expect(session.state == .disconnected)
        #expect(session.profile == nil)
        #expect(transport.configuredProfile == nil)
    }
}
