import XCTest

/// E2E of the connection page in the Mac app, light and dark, with the window kept as review pictures.
@MainActor
final class DocsMacUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testConnectionPageLightAndDark() {
        for (appearance, arguments) in [("light", [String]()), ("dark", ["-hub-dark"])] {
            let app = XCUIApplication()
            // The bare flag goes last, or AppKit takes the "YES" after it for a file to open and shows no window.
            app.launchArguments = ["-ApplePersistenceIgnoreState", "YES"] + arguments
            app.launch()
            let field = app.textFields["hub-address"]
            XCTAssertTrue(field.waitForExistence(timeout: 30))
            keep(app, "\(appearance)-1-empty")

            field.click()
            field.typeText("http://hub.example.org\r")
            XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 10))
            keep(app, "\(appearance)-2-error")

            app.terminate()
            app.launch()
            XCTAssertTrue(field.waitForExistence(timeout: 30))
            field.click()
            field.typeText("hub.example.org\r")
            XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 10))
            keep(app, "\(appearance)-3-valid")
            app.terminate()
        }
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.windows.firstMatch.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
