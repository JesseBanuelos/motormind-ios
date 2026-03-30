struct RecallRecord: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let campaignNumber: String
    let title: String
    let summary: String
    let urgency: DiagnosticCode.Urgency

    init(
        id: String? = nil,
        campaignNumber: String,
        title: String,
        summary: String,
        urgency: DiagnosticCode.Urgency
    ) {
        self.id = id ?? campaignNumber
        self.campaignNumber = campaignNumber
        self.title = title
        self.summary = summary
        self.urgency = urgency
    }
}
