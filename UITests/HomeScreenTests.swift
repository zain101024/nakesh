import XCTest

/// Adds a real widget to the simulator's home screen and photographs each step.
final class HomeScreenTests: XCTestCase {
    private let board = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    private func shot(_ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SHOT_DIR"] else { return }
        let url = URL(fileURLWithPath: dir).appendingPathComponent(name + ".png")
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: url)
    }

    private func tapButton(_ names: [String]) -> Bool {
        for name in names {
            let button = board.buttons[name].firstMatch
            if button.waitForExistence(timeout: 4) { button.tap(); sleep(2); return true }
        }
        return false
    }

    func testAddWidget() throws {
        XCUIApplication().launch()
        sleep(3)
        XCUIDevice.shared.press(.home)
        sleep(2)
        XCUIDevice.shared.press(.home)
        sleep(2)
        board.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)).press(forDuration: 2.5)
        sleep(1)
        shot("home1")
        _ = tapButton(["Edit", "تعديل", "تحرير"])
        _ = tapButton(["Add Widget", "إضافة ويدجت", "إضافة أداة"])
        shot("home2")
        let field = board.searchFields.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        field.tap()
        field.typeText("نقش")
        sleep(3)
        shot("home3")
        let cell = board.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ AND elementType != %d", "نقش", XCUIElement.ElementType.searchField.rawValue)).allElementsBoundByIndex.last { $0.isHittable }
        try XCTUnwrap(cell).tap()
        sleep(4)
        shot("home4")
        board.swipeLeft()
        sleep(2)
        shot("home5")
        let add = board.buttons.matching(NSPredicate(format: "label CONTAINS 'Add Widget' OR label CONTAINS 'إضافة'")).firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        sleep(3)
        XCUIDevice.shared.press(.home)
        sleep(6)
        shot("home6")
    }
}
