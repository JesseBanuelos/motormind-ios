import Testing
@testable import MotorMind

@Test func storedCodesCommandEncodesExpectedPayload() {
    #expect(OBDCommandCodec().encode(.storedDTCs) == "03\r")
}

@Test func codecEncodesStoredCodesCommand() {
    #expect(OBDCommand.storedDTCs.servicePayload == "03")
}

@Test func vinRequestCommandEncodesExpectedPayload() {
    #expect(OBDCommandCodec().encode(.vin) == "0902\r")
}

@Test func pendingCodesCommandEncodesExpectedPayload() {
    #expect(OBDCommandCodec().encode(.pendingDTCs) == "07\r")
}
