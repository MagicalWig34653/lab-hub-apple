import XCTest

/// E2E of the connection page in the Mac app, light and dark, with the window kept as review pictures.
@MainActor
final class DocsMacUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    func testConnectionPageLightAndDark() {
        for (appearance, flag) in [("light", "-hub-light"), ("dark", "-hub-dark")] {
            let app = XCUIApplication()
            // The bare flag goes last, or AppKit takes the "YES" after it for a file to open and shows no window.
            app.launchArguments = ["-ApplePersistenceIgnoreState", "YES", flag]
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

    func testViewMenuCanHideAndShowSidebar() {
        let app = XCUIApplication()
        app.launchArguments = ["-ApplePersistenceIgnoreState", "YES"]
        app.launch()
        defer { app.terminate() }

        let row = app.windows.firstMatch.staticTexts["Verbindung"]
        XCTAssertTrue(row.waitForExistence(timeout: 20))
        let viewMenu = app.menuBars.menuBarItems.matching(
            NSPredicate(format: "title IN %@", ["View", "Darstellung"])
        ).firstMatch
        let sidebarCommand = viewMenu.menuItems["toggleSidebar:"]
        viewMenu.click()
        sidebarCommand.click()
        XCTAssertTrue(row.waitForNonExistence(timeout: 5))
        XCTAssertTrue(app.textFields["hub-address"].exists)
        viewMenu.click()
        sidebarCommand.click()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
    }

    func testKeyboardAndHoverOnConnectionPage() {
        let app = XCUIApplication()
        app.launchArguments = ["-ApplePersistenceIgnoreState", "YES", "-hub-light"]
        app.launch()
        defer { app.terminate() }
        let field = app.textFields["hub-address"]
        let button = app.buttons["check-address"]
        let sidebar = app.staticTexts["Verbindung"]
        XCTAssertTrue(field.waitForExistence(timeout: 30))
        field.click()
        field.typeText("hub.example.org")
        keep(app, "keyboard-field-focus")
        field.typeKey(.tab, modifierFlags: [])
        keep(app, "keyboard-after-tab")
        app.typeKey(.return, modifierFlags: [])
        XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 10))
        button.hover()
        keep(app, "hover-primary-button")
        sidebar.hover()
        keep(app, "hover-sidebar")
    }

    private func keep(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.windows.firstMatch.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
