import Testing
@testable import MotorMind

@Test func decoderParsesStoredDTCResponse() throws {
    let codes = try DiagnosticDecoder().decodeStoredDTCs("43 01 33 00 00 00")
    #expect(codes.first?.code == "P0133")
}

@Test func decoderParsesPendingDTCResponse() throws {
    let codes = try DiagnosticDecoder().decodePendingDTCs("47 01 33 00 00 00")
    #expect(codes.map(\.code) == ["P0133"])
}

@Test func decoderRejectsWrongStoredResponseHeader() {
    do {
        _ = try DiagnosticDecoder().decodeStoredDTCs("47 01 33 00 00 00")
        #expect(Bool(false))
    } catch DiagnosticDecoderError.invalidResponse {
        #expect(Bool(true))
    } catch {
        #expect(Bool(false))
    }
}

@Test func decoderRejectsMalformedTokens() {
    do {
        _ = try DiagnosticDecoder().decodeStoredDTCs("NO DATA")
        #expect(Bool(false))
    } catch DiagnosticDecoderError.invalidResponse {
        #expect(Bool(true))
    } catch {
        #expect(Bool(false))
    }
}

@Test func decoderRejectsOddNibbleFragments() {
    do {
        _ = try DiagnosticDecoder().decodeStoredDTCs("43 1 33 00 00 00")
        #expect(Bool(false))
    } catch DiagnosticDecoderError.invalidResponse {
        #expect(Bool(true))
    } catch {
        #expect(Bool(false))
    }
}

@Test func decoderParsesNonPowertrainPrefixWhenPresent() throws {
    let codes = try DiagnosticDecoder().decodeStoredDTCs("43 41 33 00 00 00")
    #expect(codes.first?.code == "C0133")
}
