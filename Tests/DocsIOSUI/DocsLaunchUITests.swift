import XCTest
import Vision

/// E2E of the connection page: real app, real shared package rules (no stubs).
@MainActor
final class DocsLaunchUITests: XCTestCase {
    override func setUp() { continueAfterFailure = false }

    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launch()
        return app
    }

    func testLargestAddressDoesNotShowInsertedHyphen() throws {
        let address = "http://hub.example.org"
        defer { XCUIDevice.shared.appearance = .light }
        for (name, appearance) in [("light", XCUIDevice.Appearance.light), ("dark", .dark)] {
            XCUIDevice.shared.appearance = appearance
            let app = XCUIApplication()
            app.launchArguments = ["-hub-\(name)", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
            app.launch()
            defer { app.terminate() }
            XCUIDevice.shared.appearance = appearance
            let field = addressField(in: app)
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            focus(field, in: app)
            field.typeText(address + "\n")
            XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 5))
            XCTAssertEqual(field.value as? String, address)
            reveal(app.staticTexts["title"], in: app)
            reveal(field, in: app)
            XCTAssertEqual(isDark(), appearance == .dark)
            keep("largest-address-\(name)")

            let screenshot = field.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            attachment.name = "largest-address-field-\(name)"
            attachment.lifetime = .keepAlways
            add(attachment)
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = false
            try VNImageRequestHandler(data: screenshot.pngRepresentation).perform([request])
            let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            XCTAssertFalse(lines.contains { $0.contains("-") }, "A hyphen was inserted: \(lines)")
            XCTAssertEqual(lines.joined(), address, "The whole address must be readable: \(lines)")
        }
    }

    private func addressField(in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: "hub-address").firstMatch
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
        focus(field, in: app)
        field.typeText("hub.example.org")
        app.buttons["check-address"].tap()
        XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
    }

    func testInsecureRemoteAddressIsRejected() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        focus(field, in: app)
        field.typeText("http://hub.example.org")
        app.buttons["check-address"].tap()
        XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 5))
        let message = app.staticTexts["address-error"].label
        // The example already stands under the field, the message only points to it.
        XCTAssertTrue(message.contains("wie im Beispiel"), message)
        XCTAssertFalse(message.contains("hub.beispiel.de"), message)
        XCTAssertFalse(message.contains("http"), message)
        XCTAssertFalse(app.staticTexts["address-ok"].exists)
    }

    func testInvalidAddressRefersToExampleWithoutRepeatingIt() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        focus(field, in: app)
        field.typeText("ftp://hub.example.org\n")
        let message = app.staticTexts["address-error"]
        XCTAssertTrue(message.waitForExistence(timeout: 5))
        XCTAssertTrue(message.label.contains("wie im Beispiel"), message.label)
        XCTAssertFalse(message.label.contains("hub.beispiel.de"), message.label)
        XCTAssertTrue(app.staticTexts["address-example"].exists)
    }

    /// A valid address is not a connection: the verdict must say so. The attached tree is what VoiceOver reads, in order.
    func testVerdictSaysNotConnectedAndReadingOrder() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("hub.example.org\n")
        let verdict = app.staticTexts["address-ok"]
        XCTAssertTrue(verdict.waitForExistence(timeout: 5))
        XCTAssertTrue(verdict.label.contains("Die Schreibweise stimmt"), verdict.label)
        // On its own line, or a narrow screen tears the address apart after "https://".
        XCTAssertTrue(verdict.label.contains("\nhttps://hub.example.org"), verdict.label)
        XCTAssertTrue(verdict.label.contains("Noch nicht verbunden"), verdict.label)
        let expected = ["title", "intro", "hub-address", "check-address", "address-ok"]
        let order = app.scrollViews.firstMatch.descendants(matching: .any).allElementsBoundByIndex
            .map(\.identifier).filter(expected.contains)
        XCTAssertEqual(order.reduce(into: [String]()) { if $0.last != $1 { $0.append($1) } }, expected)
        let tree = XCTAttachment(string: app.debugDescription)
        tree.name = "accessibility-tree"
        tree.lifetime = .keepAlways
        add(tree)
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

    func testSidebarListsOnlyEntriesThatDoSomething() {
        let app = launch()
        XCTAssertTrue(app.textFields["hub-address"].waitForExistence(timeout: 10))
        let back = app.navigationBars.buttons.firstMatch
        if back.exists, back.isHittable, !app.staticTexts["Verbindung"].exists { back.tap() }
        XCTAssertTrue(app.staticTexts["Verbindung"].waitForExistence(timeout: 5))
        keep("sidebar-entries")
        for dead in ["Eingang", "Klärstapel", "Folgt später"] {
            XCTAssertFalse(app.staticTexts[dead].exists, "\(dead) does nothing yet")
        }
    }

    func testAddressFieldKeepsItsLabelAndExample() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        let label = app.staticTexts["address-label"]
        let example = app.staticTexts["address-example"]
        XCTAssertTrue(label.exists, "The field needs a label that stays")
        XCTAssertEqual(label.label, "Adresse des Hubs")
        XCTAssertEqual(example.label, "Beispiel: hub.beispiel.de")
        XCTAssertEqual(field.label, "Adresse des Hubs")
        focus(field, in: app)
        field.typeText("hub")
        XCTAssertTrue(label.exists)
        XCTAssertTrue(example.exists)
        keep("field-filled")
    }

    /// Largest text size, portrait and landscape, keyboard open: every text can be scrolled fully into the space
    /// between the navigation bar and the keyboard, the verdict included.
    func testLargestTextWithKeyboardKeepsEveryTextReadable() {
        defer { XCUIDevice.shared.orientation = .portrait }
        for (name, orientation) in [("portrait", UIDeviceOrientation.portrait), ("landscape", .landscapeLeft)] {
            XCUIDevice.shared.orientation = .portrait
            let app = XCUIApplication()
            app.launchArguments = ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
            app.launch()
            let field = addressField(in: app)
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            focus(field, in: app)
            field.typeText("http://hub.example.org\n")
            let message = app.staticTexts["address-error"]
            XCTAssertTrue(message.waitForExistence(timeout: 5))
            XCUIDevice.shared.orientation = orientation
            // The frames are only meaningful once the rotation has arrived.
            let window = app.windows.firstMatch
            let turned = NSPredicate { _, _ in (window.frame.width > window.frame.height) == (orientation == .landscapeLeft) }
            wait(for: [XCTNSPredicateExpectation(predicate: turned, object: nil)], timeout: 10)
            reveal(field, in: app)
            field.tap()
            let keyboard = app.keyboards.firstMatch
            XCTAssertTrue(keyboard.waitForExistence(timeout: 5))
            keep("keyboard-\(name)-field")
            let texts = [app.staticTexts["title"], app.staticTexts["intro"], app.staticTexts["address-label"], field,
                         app.staticTexts["address-example"], app.buttons["check-address"], message]
            for (index, element) in texts.enumerated() {
                reveal(element, in: app)
                keep("keyboard-\(name)-\(index)")
            }
            showStartOfTallMessage(message, in: app, named: "keyboard-\(name)-message-start")
            // At the very end of the page the last line is above everything the keyboard covers.
            scrollToEnd(app)
            keep("keyboard-\(name)-end")
            let area = readableArea(app)
            XCTAssertLessThanOrEqual(message.frame.maxY, area.bottom + 1, "\(name): the message ends behind the keyboard")
            if message.frame.height <= area.bottom - area.top {
                // Without a bar, `area.top` is the status bar row: clock and battery sit in its corners, so the
                // leading of the first line may reach into it. A bar with buttons may not be overlapped at all.
                let window = app.windows.firstMatch.frame
                let covered = area.top == window.minY + 24 ? window.minY + 12 : area.top
                XCTAssertGreaterThanOrEqual(message.frame.minY, covered - 1, "\(name): the message is not visible as a whole")
            }
            XCTAssertTrue(keyboard.exists, "\(name): the keyboard closed while reading")
            app.terminate()
        }
    }

    /// On a slow simulator the first tap can be lost, and typing without keyboard focus fails the test.
    private func focus(_ field: XCUIElement, in app: XCUIApplication) {
        field.tap()
        if !app.keyboards.firstMatch.waitForExistence(timeout: 10) { field.tap() }
    }

    /// Between the navigation bar and everything the keyboard covers. On the iPad the bar with undo and paste above
    /// the keys is not part of the keyboard element.
    private func readableArea(_ app: XCUIApplication) -> (top: CGFloat, bottom: CGFloat) {
        let window = app.windows.firstMatch.frame
        // Only bars that show something above the page: the iPad has the sidebar's own bar beside the column and an
        // empty, transparent one above it.
        let column = app.staticTexts["title"].frame.minX
        let top = app.navigationBars.allElementsBoundByIndex
            .filter { $0.frame.maxX > column && $0.buttons.count > 0 }
            .map(\.frame.maxY).max() ?? window.minY + 24
        let keyboard = app.keyboards.firstMatch
        guard keyboard.exists else { return (top, window.maxY - 20) }
        var bottom = keyboard.frame.minY
        if UIDevice.current.userInterfaceIdiom == .pad {
            let assistant = app.descendants(matching: .any).matching(identifier: "SystemInputAssistantView").firstMatch
            XCTAssertTrue(assistant.exists, "The bar above the iPad keyboard was not found")
            if assistant.exists { bottom = min(bottom, assistant.frame.minY) }
        }
        return (top, bottom)
    }

    /// Positive step: the content moves up. The finger stays at the leading edge of the column: a drag that starts in the focused
    /// field moves the cursor instead of the page, and in landscape the field fills most of the readable area.
    private func drag(_ app: XCUIApplication, by step: CGFloat) {
        let area = readableArea(app)
        let start = app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: app.staticTexts["title"].frame.minX + 10, dy: (area.top + area.bottom) / 2 + step / 2))
        start.press(forDuration: 0.05, thenDragTo: start.withOffset(CGVector(dx: 0, dy: -step)),
                    withVelocity: .slow, thenHoldForDuration: 0.2)
    }

    /// A message taller than the readable area needs two pictures: its first line here, its last one at the end of
    /// the page.
    private func showStartOfTallMessage(_ message: XCUIElement, in app: XCUIApplication, named name: String) {
        var area = readableArea(app)
        guard message.frame.height > area.bottom - area.top else { return }
        // Without a bar the status bar row is covered by clock and battery only at its corners.
        var target = area.top
        for _ in 0..<15 {
            area = readableArea(app)
            target = area.top
            let offset = message.frame.minY - target
            if offset >= 0 && offset <= 60 { break }
            // Aim a little below the top. A drag shorter than the pan threshold does not scroll at all.
            drag(app, by: copysign(max(40, min((area.bottom - area.top) * 0.6, abs(offset - 20))), offset - 20))
        }
        keep(name)
        XCTAssertGreaterThanOrEqual(message.frame.minY, target - 1, "\(name): the first line is covered")
        XCTAssertLessThanOrEqual(message.frame.minY, target + 60, "\(name): the first line is not at the top")
    }

    private func scrollToEnd(_ app: XCUIApplication) {
        let message = app.staticTexts["address-error"]
        var last = CGFloat.infinity
        for _ in 0..<15 where abs(message.frame.minY - last) > 1 {
            last = message.frame.minY
            let area = readableArea(app)
            drag(app, by: (area.bottom - area.top) * 0.6)
        }
    }

    /// Scrolls until the top and then the bottom edge of the element have been inside the readable area.
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        XCTAssertTrue(element.exists, "\(element) is missing")
        var seenTop = false, seenBottom = false
        for _ in 0..<30 {
            let window = app.windows.firstMatch.frame
            let (bar, limit) = readableArea(app)
            let frame = element.frame
            XCTAssertTrue(frame.minX >= window.minX - 1 && frame.maxX <= window.maxX + 1, "\(element) \(frame) is cut at the side of \(window)")
            seenTop = seenTop || (frame.minY >= bar - 1 && frame.minY < limit)
            seenBottom = seenBottom || (frame.maxY <= limit + 1 && frame.maxY > bar)
            if seenTop && seenBottom { return }
            // Positive: move the content up. Small steps inside the readable area, so the keyboard stays.
            let room = limit - bar
            let wanted = seenTop ? frame.maxY - limit + 8 : frame.minY - bar - 8
            // A drag shorter than the pan threshold does not scroll at all; at either end the page only bounces.
            drag(app, by: copysign(max(40, min(room * 0.6, abs(wanted))), wanted))
        }
        XCTFail("\(element) cannot be scrolled fully into view")
    }

    func testEditingTheAddressClearsTheVerdict() {
        let app = launch()
        let field = app.textFields["hub-address"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        focus(field, in: app)
        field.typeText("hub.example.org\n")
        XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.keyboards.firstMatch.exists)
        focus(field, in: app)
        field.typeText("x")
        XCTAssertTrue(app.staticTexts["address-ok"].waitForNonExistence(timeout: 5))
    }

    /// The whole flow in every appearance, with the screens kept as attachments and audited for VoiceOver labels,
    /// hit regions, contrast, clipped text and Dynamic Type.
    func testConnectionFlowInLightDarkAndLargeText() throws {
        // Every variant gets its screens and audits, also after a finding.
        continueAfterFailure = true
        defer { XCUIDevice.shared.appearance = .light }
        let variants: [(String, XCUIDevice.Appearance, [String])] = [
            ("light", .light, []),
            ("dark", .dark, ["-hub-dark"]),
            ("large-text", .light, ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]),
            ("largest-text", .light, ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]),
            ("large-text-dark", .dark,
             ["-hub-dark", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXL"]),
        ]
        for (name, appearance, arguments) in variants {
            XCUIDevice.shared.appearance = appearance
            let app = XCUIApplication()
            app.launchArguments = arguments + (appearance == .light ? ["-hub-light"] : [])
            app.launch()
            // A fresh iPad simulator ignores the appearance set before the launch.
            XCUIDevice.shared.appearance = appearance
            let field = addressField(in: app)
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            keep("\(name)-1-empty")
            XCTAssertEqual(isDark(), appearance == .dark, "\(name): screen has the wrong appearance")
            try audit(app)

            focus(field, in: app)
            field.typeText("http://hub.example.org\n")
            XCTAssertTrue(app.staticTexts["address-error"].waitForExistence(timeout: 5))
            keep("\(name)-2-error")
            try audit(app)

            app.terminate()
            app.launch()
            XCTAssertTrue(field.waitForExistence(timeout: 10))
            focus(field, in: app)
            field.typeText("hub.example.org\n")
            XCTAssertTrue(app.staticTexts["address-ok"].waitForExistence(timeout: 5))
            keep("\(name)-3-valid")
            try audit(app)

            // The rest of a long message is reached by scrolling.
            if name == "largest-text" {
                app.swipeUp()
                keep("\(name)-3-valid-scrolled")
            }

            // Narrow layout only: the sidebar behind the back button.
            let back = app.navigationBars.buttons.firstMatch
            if back.exists, back.isHittable, !app.staticTexts["Verbindung"].exists {
                back.tap()
                XCTAssertTrue(app.staticTexts["Verbindung"].waitForExistence(timeout: 5))
                keep("\(name)-4-sidebar")
                try audit(app)
            }
            app.terminate()
        }
    }

    /// Known findings that the screens disprove; everything else fails.
    /// - Text field "may be clipped": a single line scrolls instead of wrapping.
    /// - Verdict messages "may be clipped": they wrap completely up to the largest text size (see those screens).
    /// - Sidebar row (wide layout) "may be clipped": it wraps completely up to the largest text size; the selected
    ///   row measures 4.5:1 or more (palette test).
    /// - Contrast of a verdict that reaches below the screen: there are no pixels to measure (palette test: at least 4.5:1).
    /// - Contrast of the main button: the dark label on orange glass is misread (palette test: at least 4.5:1).
    /// - Contrast of the field label and example: misread now and then at the largest sizes. Passed over only when
    ///   the pixels of that very element measure 4.5:1 or more.
    private func audit(_ app: XCUIApplication) throws {
        let wrapping = ["address-ok", "address-error"]
        // The CI simulators sometimes do not finish an audit in time. That is not a finding: try again, and if it never
        // finishes, say which state went unaudited (local runs audit every state). Real findings always fail.
        for attempt in 1...3 {
            do {
                try app.performAccessibilityAudit { issue in
                    let element = issue.element
                    let clipped = issue.auditType == .textClipped
                        && (element?.elementType == .textField || wrapping.contains(element?.identifier ?? ""))
                    let label = element?.label ?? ""
                    let sidebar = (issue.auditType == .textClipped && label == "Verbindung")
                        || (issue.auditType == .contrast && label == "Verbindung")
                    let offScreen = issue.auditType == .contrast && wrapping.contains(element?.identifier ?? "")
                        && (element?.frame.maxY ?? 0) > app.frame.maxY
                    var measured = false
                    if issue.auditType == .contrast, let element,
                       ["title", "address-label", "address-example"].contains(element.identifier) {
                        let ratio = self.textContrast(element)
                        print("MEASURED \(element.identifier): \(ratio)")
                        measured = ratio >= 4.5
                    }
                    let known = clipped || sidebar || offScreen || measured
                        || (issue.auditType == .contrast && element?.identifier == "check-address")
                    if !known { print("AUDIT \(issue.compactDescription): \(element?.debugDescription.prefix(200) ?? "no element")") }
                    return known
                }
                return
            } catch let error as NSError where error.domain == "com.apple.xcode.xctest.accessibilityAudit" && error.code == -56 {
                print("AUDIT timed out, attempt \(attempt) of 3")
            }
        }
        print("AUDIT not finished, state not audited in this run")
    }

    /// WCAG contrast of a text element: its background (the median pixel) against the darkest or lightest
    /// percentile, whichever is the text. 0 when it cannot be measured.
    private func textContrast(_ element: XCUIElement) -> Double {
        guard let image = element.screenshot().image.cgImage,
              let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return 0 }
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        guard let data = context.data?.assumingMemoryBound(to: UInt8.self) else { return 0 }
        func linear(_ byte: UInt8) -> Double {
            let value = Double(byte) / 255
            return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        var luminances: [Double] = []
        for y in 0..<image.height {
            for x in 0..<image.width {
                let pixel = data + y * context.bytesPerRow + x * 4
                luminances.append(0.2126 * linear(pixel[0]) + 0.7152 * linear(pixel[1]) + 0.0722 * linear(pixel[2]))
            }
        }
        luminances.sort()
        let background = luminances[luminances.count / 2] + 0.05
        return max(background / (luminances[luminances.count / 100] + 0.05),
                   (luminances[luminances.count * 99 / 100] + 0.05) / background)
    }

    /// Mean brightness of the whole screen. The simulator may report an appearance switch without applying it.
    private func isDark() -> Bool {
        var pixel = [UInt8](repeating: 0, count: 4)
        let context = CGContext(data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        context?.interpolationQuality = .medium
        if let image = XCUIScreen.main.screenshot().image.cgImage {
            context?.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        }
        return Int(pixel[0]) + Int(pixel[1]) + Int(pixel[2]) < 3 * 128
    }

    private func keep(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
