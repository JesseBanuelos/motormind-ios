@MainActor
final class ScannerSession {
    private var transport: any ScannerTransport
    private let detector: any ScannerProfileDetecting

    private(set) var state: ScannerConnectionState = .disconnected
    private(set) var profile: ScannerProfile?

    init(transport: some ScannerTransport, detector: ScannerProfileDetector = .default) {
        self.transport = transport
        self.detector = detector
    }

    init<Detector: ScannerProfileDetecting>(
        transport: some ScannerTransport,
        detector: Detector
    ) {
        self.transport = transport
        self.detector = detector
    }

    func connect(
        timeout: Double? = nil,
        retryPolicy: ScannerRetryPolicy = .none
    ) async throws {
        state = .connecting

        do {
            try await transport.connect(timeout: timeout, retryPolicy: retryPolicy)
            profile = try await detector.detectProfile(for: transport)
            await transport.configure(profile: profile)
            state = .connected
        } catch {
            state = .disconnected
            profile = nil
            await transport.configure(profile: nil)
            try? await transport.disconnect()
            throw error
        }
    }

    func disconnect() async throws {
        state = .disconnected

        do {
            try await transport.disconnect()
        } catch {
            profile = nil
            await transport.configure(profile: nil)
            throw error
        }

        profile = nil
        await transport.configure(profile: nil)
    }
}
