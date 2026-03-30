struct OBDCommandCodec: Sendable {
    func encode(_ command: OBDCommand) -> String {
        command.servicePayload + "\r"
    }
}
