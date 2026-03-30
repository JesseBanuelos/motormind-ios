enum OBDCommand: Sendable {
    case vin
    case storedDTCs
    case pendingDTCs

    var servicePayload: String {
        switch self {
        case .vin:
            return "0902"
        case .storedDTCs:
            return "03"
        case .pendingDTCs:
            return "07"
        }
    }
}
