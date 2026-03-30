import XCTest

final class MotorMindUITests: XCTestCase {
    func testAppLaunchShowsOnboardingTitle() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["MotorMind"].waitForExistence(timeout: 5))
    }
}
