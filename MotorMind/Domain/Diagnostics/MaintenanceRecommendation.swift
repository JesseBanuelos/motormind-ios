struct MaintenanceRecommendation: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let title: String
    let summary: String
    let urgency: DiagnosticCode.Urgency

    init(id: String? = nil, title: String, summary: String, urgency: DiagnosticCode.Urgency) {
        self.id = id ?? title
        self.title = title
        self.summary = summary
        self.urgency = urgency
    }
}
