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
            let contrast = labelContrast(app.buttons["check-address"])
            XCTAssertGreaterThanOrEqual(contrast, 4.5, "\(name): the label of the main button is too faint")
            XCTAssertFalse(app.staticTexts["Eingang"].exists)
            XCTAssertFalse(app.staticTexts["Klärstapel"].exists)
            app.terminate()
        }
    }

    /// Contrast between the darkest pixels (the label) and the typical pixel (the fill) in the middle of the button.
    /// A light label leaves nothing darker than the fill, so it fails as well.
    private func labelContrast(_ button: XCUIElement) -> Double {
        var rect = CGRect.zero
        guard let image = button.screenshot().image.cgImage(forProposedRect: &rect, context: nil, hints: nil)
        else { return 0 }
        // The corners outside the capsule show the window behind it.
        let inner = CGRect(x: image.width * 15 / 100, y: image.height / 5,
                           width: image.width * 70 / 100, height: image.height * 3 / 5)
        guard let middle = image.cropping(to: inner),
              let context = CGContext(data: nil, width: middle.width, height: middle.height, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return 0 }
        context.draw(middle, in: CGRect(x: 0, y: 0, width: middle.width, height: middle.height))
        guard let data = context.data?.assumingMemoryBound(to: UInt8.self) else { return 0 }
        func linear(_ byte: UInt8) -> Double {
            let value = Double(byte) / 255
            return value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        var luminances: [Double] = []
        for y in 0..<middle.height {
            for x in 0..<middle.width {
                let pixel = data + y * context.bytesPerRow + x * 4
                luminances.append(0.2126 * linear(pixel[0]) + 0.7152 * linear(pixel[1]) + 0.0722 * linear(pixel[2]))
            }
        }
        luminances.sort()
        return (luminances[luminances.count / 2] + 0.05) / (luminances[luminances.count / 100] + 0.05)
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
