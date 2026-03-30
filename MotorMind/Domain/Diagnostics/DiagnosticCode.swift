struct DiagnosticCode: Identifiable, Codable, Equatable, Comparable, Sendable {
    enum Urgency: Int, Codable, Comparable, Sendable {
        case stopAndInspect = 0
        case soon = 1
        case monitor = 2
        case info = 3

        static func < (lhs: Urgency, rhs: Urgency) -> Bool {
            lhs.rawValue < rhs.rawValue
        }
    }

    let id: String
    let code: String
    let summary: String
    let urgency: Urgency

    init(id: String? = nil, code: String, summary: String, urgency: Urgency) {
        self.id = id ?? code
        self.code = code
        self.summary = summary
        self.urgency = urgency
    }

    static func < (lhs: DiagnosticCode, rhs: DiagnosticCode) -> Bool {
        if lhs.urgency != rhs.urgency {
            return lhs.urgency < rhs.urgency
        }

        return lhs.code < rhs.code
    }
}
