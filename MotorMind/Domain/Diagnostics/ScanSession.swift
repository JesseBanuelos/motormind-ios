struct ScanSession: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let vehicleID: String
    let codes: [DiagnosticCode]

    init(
        id: String,
        vehicleID: String,
        codes: [DiagnosticCode]
    ) {
        self.id = id
        self.vehicleID = vehicleID
        self.codes = codes
    }

    var codesByUrgency: [DiagnosticCode] {
        codes.sorted()
    }
}
