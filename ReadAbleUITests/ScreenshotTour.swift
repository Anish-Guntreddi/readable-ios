import XCTest

final class ScreenshotTour: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    private func snap(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testTour() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Library"].waitForExistence(timeout: 10))
        snap("01-library", app)

        app.staticTexts["Why Cities Hum"].tap()
        XCTAssertTrue(app.buttons["Read Aloud"].waitForExistence(timeout: 5))
        snap("02-reader", app)

        app.buttons["Text Settings"].tap()
        XCTAssertTrue(app.staticTexts["Text Size"].waitForExistence(timeout: 5))
        snap("03-typography", app)
    }
}
