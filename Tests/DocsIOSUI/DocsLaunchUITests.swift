import XCTest

/// E2E of the empty shell: real app, real shared package rules (no stubs).
final class DocsLaunchUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        return app
    }

    func testStartShowsTitleAndAddressField() {
        let app = launch()
        XCTAssertTrue(app.staticTexts["title"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.textFields["hub-address"].exists)
    }

    func testValidAddressIsAccepted() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("hub.example.org")
        app.buttons["check-address"].tap()
        XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
    }

    func testInsecureRemoteAddressIsRejected() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("http://hub.example.org")
        app.buttons["check-address"].tap()
        XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["address-ok"].exists)
    }
}
