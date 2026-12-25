import XCTest

/// E2E of the connection page: real app, real shared package rules (no stubs).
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

    /// Without a selection binding the sidebar row did nothing once the user had gone back on iPhone.
    func testSidebarLeadsBackToConnection() throws {
        let app = launch()
        XCTAssertTrue(app.textFields["hub-address"].waitForExistence(timeout: 10))
        let back = app.navigationBars.buttons.firstMatch
        try XCTSkipUnless(back.exists, "Wide layout: sidebar and page are visible together")
        back.tap()
        let row = app.staticTexts["Verbindung"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()
        XCTAssertTrue(app.textFields["hub-address"].waitForExistence(timeout: 5))
    }

    func testEditingTheAddressClearsTheVerdict() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("hub.example.org\n")
        XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.keyboards.firstMatch.exists)
        field.tap()
        field.typeText("x")
        XCTAssertTrue(app.staticTexts["address-ok"].waitForNonExistence(timeout: 5))
    }

    /// The whole flow in every appearance, with the screens kept as attachments and audited for VoiceOver labels,
    /// hit regions, contrast, clipped text and Dynamic Type.
    func testConnectionFlowInLightDarkAndLargeText() throws {
        defer { XCUIDevice.shared.appearance = .light }
        let variants: [(String, XCUIDevice.Appearance, [String])] = [
            ("light", .light, []),
            ("dark", .dark, []),
            ("large-text", .light, ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]),
        ]
        for (name, appearance, arguments) in variants {
            XCUIDevice.shared.appearance = appearance
            let app = XCUIApplication()
            app.launchArguments = arguments
            app.launch()
            let field = app.textFields["hub-address"]
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            keep("\(name)-1-empty")
            try app.performAccessibilityAudit()

            field.tap()
            field.typeText("http://hub.example.org\n")
            XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 5))
            keep("\(name)-2-error")
            try app.performAccessibilityAudit()

            app.terminate()
            app.launch()
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            field.tap()
            field.typeText("hub.example.org\n")
            XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
            keep("\(name)-3-valid")
            try app.performAccessibilityAudit()
            app.terminate()
        }
    }

    private func keep(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
