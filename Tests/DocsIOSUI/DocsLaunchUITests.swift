import XCTest

/// Throwaway audit walk (not part of the product): screenshots per state and measured frames.
final class AuditUITests: XCTestCase {
    private var out: String { ProcessInfo.processInfo.environment["AUDIT_OUT"]! }
    private var device: String { ProcessInfo.processInfo.environment["AUDIT_DEVICE"]! }

    override func setUp() { continueAfterFailure = true }

    private func shot(_ name: String) {
        Thread.sleep(forTimeInterval: 1.0)
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: URL(fileURLWithPath: "\(out)/\(device)-\(name).png"))
    }

    private func log(_ line: String) {
        let url = URL(fileURLWithPath: "\(out)/\(device)-measure.txt")
        let old = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
        try? (old + line + "\n").write(to: url, atomically: true, encoding: .utf8)
    }

    private func frame(_ name: String, _ element: XCUIElement) {
        guard element.exists else { return log("\(name): missing") }
        let f = element.frame
        log("\(name): x=\(Int(f.minX)) y=\(Int(f.minY)) w=\(f.width) h=\(f.height) label=\(element.label)")
    }

    private func launch(_ args: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = args
        app.launch()
        _ = app.textFields["hub-address"].waitForExistence(timeout: 15)
        return app
    }

    private func enter(_ app: XCUIApplication, _ text: String) {
        let field = app.textFields["hub-address"]
        field.tap()
        if !text.isEmpty { field.typeText(text) }
        app.buttons["check-address"].tap()
    }

    private func walk(_ mode: String) {
        var app = launch()
        shot("\(mode)-1-start")
        if mode == "light" {
            frame("window", app.windows.firstMatch)
            frame("field", app.textFields["hub-address"])
            frame("button", app.buttons["check-address"])
            frame("title", app.staticTexts["title"])
            log("field placeholder=\(app.textFields["hub-address"].placeholderValue ?? "nil")")
            app.textFields["hub-address"].tap()
            shot("\(mode)-2-keyboard")
        }
        enter(app, "")
        shot("\(mode)-3-error-empty")
        app = launch(); enter(app, "http://hub.example.org"); shot("\(mode)-4-error-http")
        app = launch(); enter(app, "hub beispiel"); shot("\(mode)-5-error-invalid")
        app = launch(); enter(app, "hub.example.org"); shot("\(mode)-6-ok")
        app.textFields["hub-address"].tap()
        app.textFields["hub-address"].typeText(" x y")
        log("\(mode) after editing: ok-message still shown=\(app.staticTexts["address-ok"].exists) value=\(app.textFields["hub-address"].value ?? "")")
        shot("\(mode)-7-stale-ok")
    }

    func testLight() { XCUIDevice.shared.appearance = .light; walk("light") }
    func testDark() { XCUIDevice.shared.appearance = .dark; walk("dark") }

    func testLargeText() {
        XCUIDevice.shared.appearance = .light
        let app = launch(["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"])
        shot("xxxl-1-start")
        enter(app, "http://hub.example.org")
        shot("xxxl-4-error-http")
        frame("xxxl button", app.buttons["check-address"])
        frame("xxxl error", app.staticTexts["address-error"])
        app.swipeUp()
        shot("xxxl-4-after-swipe")
    }

    func testSidebar() {
        XCUIDevice.shared.appearance = .light
        let app = launch()
        log("navbar buttons at start: \(app.navigationBars.buttons.allElementsBoundByIndex.map { $0.label })")
        if !app.staticTexts["Eingang"].exists {
            let back = app.navigationBars.buttons.firstMatch
            if back.exists { frame("back", back); back.tap() }
        }
        shot("light-8-sidebar")
        for row in ["Verbindung", "Eingang", "Klärstapel"] {
            let text = app.staticTexts[row]
            frame("row \(row)", app.cells.containing(.staticText, identifier: row).firstMatch)
            if text.exists { text.tap() }
            Thread.sleep(forTimeInterval: 0.8)
            log("after tapping \(row): sidebar shown=\(app.staticTexts["Eingang"].exists) address field shown=\(app.textFields["hub-address"].exists && app.textFields["hub-address"].isHittable)")
        }
        shot("light-9-sidebar-after-taps")
        app.swipeLeft()
        log("after swipe left: address field shown=\(app.textFields["hub-address"].exists && app.textFields["hub-address"].isHittable)")
        XCUIDevice.shared.appearance = .dark
        shot("dark-8-sidebar")
        XCUIDevice.shared.appearance = .light
    }

    func testLandscape() {
        XCUIDevice.shared.appearance = .light
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = launch()
        shot("landscape-1-start")
        enter(app, "http://hub.example.org")
        shot("landscape-4-error-http")
        XCUIDevice.shared.orientation = .portrait
    }

    /// Dark states that the first run lost to a simulator crash; one launch per state.
    func testDarkStates() {
        XCUIDevice.shared.appearance = .dark
        var app = launch(); shot("dark2-1-start")
        app = launch(); enter(app, "http://hub.example.org"); shot("dark2-4-error-http")
        app = launch(); enter(app, "hub beispiel"); shot("dark2-5-error-invalid")
        app = launch(); enter(app, "hub.example.org"); shot("dark2-6-ok")
        XCUIDevice.shared.appearance = .light
    }

    /// Apple's accessibility audit on the connection screen and on the sidebar, light and dark.
    func testAccessibilityAudit() {
        for (name, appearance) in [("light", XCUIDevice.Appearance.light), ("dark", XCUIDevice.Appearance.dark)] {
            XCUIDevice.shared.appearance = appearance
            let app = launch()
            enter(app, "http://hub.example.org")
            audit(app, "\(name) connection")
            if !app.staticTexts["Eingang"].exists { app.navigationBars.buttons.firstMatch.tap() }
            Thread.sleep(forTimeInterval: 1.0)
            audit(app, "\(name) sidebar")
        }
        XCUIDevice.shared.appearance = .light
    }

    private func audit(_ app: XCUIApplication, _ context: String) {
        log("audit \(context): start")
        do {
            try app.performAccessibilityAudit { issue in
                self.log("audit \(context): \(issue.compactDescription) | \(issue.element?.label ?? issue.element?.identifier ?? "-")")
                return true
            }
        } catch { log("audit \(context): failed \(error)") }
        log("audit \(context): done")
    }

    /// Dark states; the appearance is set from outside with simctl.
    func testDarkOnly() {
        var app = launch(); shot("dark3-1-start")
        enter(app, ""); shot("dark3-3-error-empty")
        app = launch(); enter(app, "http://hub.example.org"); shot("dark3-4-error-http")
        app = launch(); enter(app, "hub beispiel"); shot("dark3-5-error-invalid")
        app = launch(); enter(app, "hub.example.org"); shot("dark3-6-ok")
        app = launch()
        if !app.staticTexts["Eingang"].exists { app.navigationBars.buttons.firstMatch.tap() }
        shot("dark3-8-sidebar")
    }
}
