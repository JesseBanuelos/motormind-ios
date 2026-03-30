struct ScannerProfile: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let name: String
    let description: String?

    init(id: String, name: String, description: String? = nil) {
        self.id = id
        self.name = name
        self.description = description
    }

    static let genericOBDII = Self(
        id: "scanner-profile-generic-obdii",
        name: "Generic OBD-II",
        description: "Baseline profile for standard OBD-II adapters."
    )
}
