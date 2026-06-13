import XCTest

final class SmokeUITests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    func testLibraryAndReaderRender() {
        let app = XCUIApplication()
        app.launch()

        // Library with seeded documents.
        XCTAssertTrue(app.navigationBars["Library"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["Why Cities Hum"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["A Short Guide to Reading Slowly"].exists)

        // Open the reader: first paragraph text appears.
        app.staticTexts["Why Cities Hum"].tap()
        XCTAssertTrue(app.buttons["Read Aloud"].waitForExistence(timeout: 5))

        // Typography sheet opens and has the controls.
        app.buttons["Text Settings"].tap()
        XCTAssertTrue(app.staticTexts["Text Size"].waitForExistence(timeout: 5))
        app.swipeDown(velocity: .fast)

        // Add a bookmark, then see it listed.
        XCTAssertTrue(app.buttons["Add Bookmark"].waitForExistence(timeout: 5))
        app.buttons["Add Bookmark"].tap()
        app.buttons["Bookmarks"].tap()
        XCTAssertTrue(app.staticTexts["Stand on any downtown corner at dusk and close your eyes. A…"]
            .waitForExistence(timeout: 5) || app.cells.firstMatch.waitForExistence(timeout: 2))
    }

    func testVoiceOverLabelsExistOnControls() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["Why Cities Hum"].waitForExistence(timeout: 10))
        app.staticTexts["Why Cities Hum"].tap()

        // Accessibility contract: every control carries an explicit label.
        XCTAssertTrue(app.buttons["Read Aloud"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Add Bookmark"].exists)
        XCTAssertTrue(app.buttons["Speech Rate"].exists)
        XCTAssertTrue(app.buttons["Text Settings"].exists)
        XCTAssertTrue(app.buttons["Bookmarks"].exists)
        XCTAssertTrue(app.progressIndicators["Reading progress"].exists)
    }
}
