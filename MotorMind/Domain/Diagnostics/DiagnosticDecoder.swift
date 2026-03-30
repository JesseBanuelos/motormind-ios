enum DiagnosticDecoderError: Error, Equatable, Sendable {
    case invalidResponse
}

struct DiagnosticDecoder: Sendable {
    func decodeStoredDTCs(_ response: String) throws -> [DiagnosticCode] {
        try decode(response, expectedHeader: 0x43)
    }

    func decodePendingDTCs(_ response: String) throws -> [DiagnosticCode] {
        try decode(response, expectedHeader: 0x47)
    }

    private func decode(_ response: String, expectedHeader: UInt8) throws -> [DiagnosticCode] {
        let bytes = try Self.parseBytes(from: response)
        guard bytes.count >= 3, bytes[0] == expectedHeader else {
            throw DiagnosticDecoderError.invalidResponse
        }

        var codes: [DiagnosticCode] = []
        var index = 1

        while index + 1 < bytes.count {
            let firstByte = bytes[index]
            let secondByte = bytes[index + 1]

            if firstByte == 0, secondByte == 0 {
                break
            }

            codes.append(Self.decodeCode(firstByte: firstByte, secondByte: secondByte))
            index += 2
        }

        return codes
    }

    private static func parseBytes(from response: String) throws -> [UInt8] {
        let tokens = response.split(whereSeparator: { $0.isWhitespace || $0 == "," })

        guard !tokens.isEmpty else {
            throw DiagnosticDecoderError.invalidResponse
        }

        var bytes: [UInt8] = []
        bytes.reserveCapacity(tokens.count)

        for token in tokens {
            guard token.count == 2, token.allSatisfy({ $0.isHexDigit }),
                  let byte = UInt8(token, radix: 16) else {
                throw DiagnosticDecoderError.invalidResponse
            }

            bytes.append(byte)
        }

        return bytes
    }

    private static func decodeCode(firstByte: UInt8, secondByte: UInt8) -> DiagnosticCode {
        let systemPrefixes: [Character] = ["P", "C", "B", "U"]
        let systemIndex = Int((firstByte & 0xC0) >> 6)
        let code = String(systemPrefixes[systemIndex])
            + String((firstByte & 0x30) >> 4)
            + String(firstByte & 0x0F)
            + String((secondByte & 0xF0) >> 4)
            + String(secondByte & 0x0F)

        return DiagnosticCode(code: code, summary: "", urgency: .info)
    }
}
