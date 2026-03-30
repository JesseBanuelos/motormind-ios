struct Vehicle: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let year: Int
    let make: String
    let model: String

    var displayName: String {
        "\(year) \(make) \(model)"
    }
}
