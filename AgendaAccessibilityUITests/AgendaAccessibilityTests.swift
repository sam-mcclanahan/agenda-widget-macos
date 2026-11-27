import XCTest

@MainActor
final class AgendaAccessibilityTests: XCTestCase {
    func testSmallEventLabels() {
        assertEventLabels(in: launch("--small"))
    }

    func testMediumEventLabels() {
        assertEventLabels(in: launch("--medium"))
    }

    func testSmallAccessibilityAudit() throws {
        try audit("--small")
    }

    func testMediumAccessibilityAudit() throws {
        try audit("--medium")
    }

    private func audit(_ size: String) throws {
        let app = launch(size)
        continueAfterFailure = true
        try app.performAccessibilityAudit { issue in
            print("Accessibility audit: \(issue.compactDescription); \(issue.element?.debugDescription ?? "no element")")
            return false
        }
    }

    private func launch(_ size: String) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [size, "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        app.launch()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 5), app.debugDescription)
        XCTAssertEqual(window.frame.width, size == "--medium" ? 344 : 164, accuracy: 1)
        XCTAssertTrue(eventQuery(in: app, title: "Travel day").firstMatch.waitForExistence(timeout: 5), app.debugDescription)
        return app
    }

    private func assertEventLabels(in app: XCUIApplication) {
        for (title, time, calendar) in [
            ("Travel day", "All day", "Personal"),
            ("Weekly planning", "10:30–11:30 AM", "Work"),
            ("Pick up library books", "4:15–4:45 PM", "Personal")
        ] {
            let matches = eventQuery(in: app, title: title).allElementsBoundByIndex
            XCTAssertEqual(matches.count, 1, "Expected a single accessibility element for \(title)")
            guard let match = matches.first else { continue }
            XCTAssertEqual(match.elementType, .staticText, "Expected a static text role for \(title)")
            let spokenText = (match.value as? String) ?? match.label
            XCTAssertEqual(normalize(spokenText), normalize("\(title), \(time), \(calendar)"))
        }
    }

    private func eventQuery(in app: XCUIApplication, title: String) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", title, title))
    }

    private func normalize(_ label: String) -> String {
        label.filter { !$0.isWhitespace && $0 != "\u{200E}" && $0 != "\u{200F}" }
    }
}
