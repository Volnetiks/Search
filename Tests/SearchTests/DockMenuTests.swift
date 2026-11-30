import AppKit
import XCTest
@testable import Search

/// The Dock icon's menu: New Window and New Private Tab (idea 1490), or New
/// Private Window with Private tabs open in a private window.
@MainActor
final class DockMenuTests: XCTestCase {
    override class func setUp() {
        TestWorld.enter()
        super.setUp()
    }

    func testDockMenuOffersNewWindowAndPrivateTab() throws {
        let prefs = Shared.prefs
        let saved = prefs.privateWindows
        defer { prefs.privateWindows = saved }
        let links = Links()
        prefs.privateWindows = false
        let menu = try XCTUnwrap(links.applicationDockMenu(NSApplication.shared))
        XCTAssertEqual(menu.items.map(\.title), ["New Window", "New Private Tab"])
        XCTAssertTrue(menu.items.allSatisfy { $0.target === links && $0.action != nil })
        prefs.privateWindows = true
        let windowed = try XCTUnwrap(links.applicationDockMenu(NSApplication.shared))
        XCTAssertEqual(windowed.items.map(\.title), ["New Window", "New Private Window"])
    }
}
