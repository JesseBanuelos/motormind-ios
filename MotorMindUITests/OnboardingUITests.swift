import Foundation
import XCTest

final class OnboardingUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func testOnboardingShowsContinueButton() {
        let app = XCUIApplication()
        let suite = "MotorMind.UITests.\(UUID().uuidString)"
        app.launchArguments = [
            "-MotorMindAuthState", "signedOut",
            "-MotorMindAuthPersistenceSuite", suite
        ]
        app.launchEnvironment["MOTOR_MIND_AUTH_PERSISTENCE_SUITE"] = suite
        app.launch()

        XCTAssertTrue(app.staticTexts["MotorMind"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["onboarding.continue"].exists)
    }

    func testSignedInLaunchStartsInGarage() {
        let app = XCUIApplication()
        let suite = "MotorMind.UITests.\(UUID().uuidString)"
        app.launchArguments = [
            "-MotorMindAuthState", "signedIn",
            "-MotorMindAuthPersistenceSuite", suite
        ]
        app.launchEnvironment["MOTOR_MIND_AUTH_PERSISTENCE_SUITE"] = suite
        app.launch()

        XCTAssertTrue(app.staticTexts["Garage"].waitForExistence(timeout: 5))
    }
}
