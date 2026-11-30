import AppKit
import XCTest
@testable import Search

/// Private windows (Settings › Tabs › Private tabs open in a private window):
/// a window of its own whose every tab keeps nothing, with none of the
/// regular windows' spaces or pins, never written down; and the violet that
/// says private, in that window and on a private tab among the others.
@MainActor
final class PrivateWindowTests: XCTestCase {
    override class func setUp() {
        TestWorld.enter()
        super.setUp()
    }

    private func withPrivateWindow(_ body: (Browser) -> Void) {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        let prefs = Shared.prefs
        let saved = prefs.usesSpaces
        defer { prefs.usesSpaces = saved }
        prefs.usesSpaces = true
        let browser = Browser(record: WindowRecord(), privateWindow: true)
        defer { browser.closeAll() }
        body(browser)
    }

    func testOffUnlessTurnedOn() {
        let key = "tabs.privateWindow"
        let saved = Store.settings.object(forKey: key)
        defer { Store.settings.set(saved, forKey: key) }
        Store.settings.removeObject(forKey: key)
        XCTAssertFalse(Preferences().privateWindows)
        XCTAssertNil(Store.settings.object(forKey: key), "nothing written for the default")
        Store.settings.set(true, forKey: key)
        XCTAssertTrue(Preferences().privateWindows)
        for word in ["private window", "incognito", "private browsing"] {
            XCTAssertTrue(SettingsIndex.find(word).contains { $0.id == key }, word)
        }
    }

    func testItOpensOnOnePrivateTabAndNoPins() {
        withPrivateWindow { browser in
            XCTAssertEqual(browser.tabs.count, 1)
            XCTAssertTrue(browser.tabs.allSatisfy(\.shy))
            XCTAssertTrue(browser.tabs.allSatisfy { $0.pin == nil }, "no pins from the regular windows")
            XCTAssertFalse(browser.usesFiles, "never the profile's session files")
        }
    }

    func testEveryTabOpenedThereIsPrivate() {
        withPrivateWindow { browser in
            browser.newTab()
            browser.open(URL(string: "https://example.com")!, foreground: false)
            XCTAssertEqual(browser.tabs.count, 2, "⌘T over the blank private tab moves it, never a second blank")
            XCTAssertTrue(browser.tabs.allSatisfy(\.shy))
        }
    }

    func testNoSpacesShow() {
        withPrivateWindow { browser in
            XCTAssertTrue(browser.prefs.usesSpaces)
            XCTAssertFalse(browser.showsSpaces)
            XCTAssertTrue(browser.shownSpaces.isEmpty)
            XCTAssertFalse(browser.showsPinFolderRows)
            XCTAssertFalse(browser.mirrors, "never one of Same tabs in every window")
            XCTAssertFalse(browser.merges)
        }
    }

    func testWearsTheVioletWhateverTheSpace() {
        withPrivateWindow { browser in
            XCTAssertEqual(browser.wash, PrivateLook.wash)
            XCTAssertEqual(browser.washStrength, PrivateLook.strength)
            XCTAssertEqual(browser.windowName, "Private Window")
        }
    }

    func testARegularWindowIsUnchanged() {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        let browser = Browser(record: WindowRecord())
        defer { browser.closeAll() }
        XCTAssertFalse(browser.privateWindow)
        XCTAssertEqual(browser.showsSpaces, browser.prefs.usesSpaces)
        XCTAssertEqual(browser.shownSpaces.map(\.id), browser.spaces.map(\.id))
    }

    func testTabsDontCrossBetweenPrivateAndRegular() {
        withPrivateWindow { shy in
            let regular = Browser(record: WindowRecord())
            defer { regular.closeAll() }
            regular.open(URL(string: "https://example.com")!, foreground: true)
            let tab = regular.tabs.last!
            let before = regular.tabs.count
            regular.moveToWindow(tab, shy)
            XCTAssertEqual(regular.tabs.count, before, "a regular tab stays out of the private window")
            XCTAssertFalse(shy.tabs.contains { $0.id == tab.id })
        }
    }
}
