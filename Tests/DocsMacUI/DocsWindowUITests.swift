import XCTest

/// E2E on the Mac: the window cannot be dragged so small that the connection page is cut off.
@MainActor
final class DocsWindowUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testSmallestWindowStillShowsTheWholePage() {
        for (name, arguments) in [("light", []), ("dark", ["-hub-dark"])] as [(String, [String])] {
            let app = XCUIApplication()
            // No restored window size from an earlier run.
            app.launchArguments = ["-ApplePersistenceIgnoreState", "YES"] + arguments
            app.launch()
            let window = app.windows.firstMatch
            XCTAssertTrue(window.waitForExistence(timeout: 20))
            let field = app.textFields["hub-address"]
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            field.click()
            field.typeText("http://hub.example.org\n")
            let message = element("address-error", in: app)
            XCTAssertTrue(message.waitForExistence(timeout: 5))

            // Drag the lower right corner towards the upper left one, as far as the window lets us.
            let corner = window.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 1))
                .withOffset(CGVector(dx: -1, dy: -1))
            corner.click(forDuration: 0.3, thenDragTo: window.coordinate(withNormalizedOffset: .zero))
            keep(window, "mac-\(name)-smallest")

            XCTAssertGreaterThanOrEqual(window.frame.width, 640, "window became narrower than its minimum")
            XCTAssertGreaterThanOrEqual(window.frame.height, 440, "window became lower than its minimum")
            for identifier in ["title", "subtitle", "address-label", "hub-address", "address-example", "check-address", "address-error"] {
                let item = element(identifier, in: app)
                XCTAssertTrue(item.exists, "\(identifier) is missing")
                XCTAssertTrue(window.frame.contains(item.frame), "\(identifier) \(item.frame) leaves the window \(window.frame)")
            }
            XCTAssertFalse(app.staticTexts["Eingang"].exists)
            XCTAssertFalse(app.staticTexts["Klärstapel"].exists)
            app.terminate()
        }
    }

    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.windows.firstMatch.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    private func keep(_ window: XCUIElement, _ name: String) {
        let attachment = XCTAttachment(screenshot: window.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
