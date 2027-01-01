import XCTest

final class master_itUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testAddTimestampInIsolatedStore() throws {
        let app = XCUIApplication()
        app.launchArguments.append("--test-in-memory-store")
        app.launch()
        let add = app.buttons["add-item"]
        XCTAssertTrue(add.waitForExistence(timeout: 10))
        add.tap()
        XCTAssertTrue(app.descendants(matching: .any)["timestamp-row"].firstMatch.waitForExistence(timeout: 10))
    }
}
