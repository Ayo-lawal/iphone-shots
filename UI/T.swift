import XCTest
final class T: XCTestCase {
    let app = XCUIApplication(bundleIdentifier: "com.apple.shortcuts"), home = XCUIApplication(bundleIdentifier: "com.apple.springboard")
    var n = 0
    let start = Date()
    func shot(_ name: String) {
        n += 1; let f = "/tmp/shots/\(String(format: "%02d", n))-\(name)"
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: f + ".png"))
        try? app.debugDescription.write(toFile: f + ".txt", atomically: true, encoding: .utf8)
        print("SHOT", n, name, Int(Date().timeIntervalSince(start)))
    }
    func find(_ label: String, in a: XCUIApplication? = nil, _ wait: Double = 4) -> XCUIElement? {
        let a = a ?? app, end = Date() + wait
        repeat {
            for q in [a.buttons, a.cells, a.switches, a.staticTexts, a.otherElements] {
                let m = q.matching(NSPredicate(format: "label ==[c] %@ OR identifier ==[c] %@", label, label)).allElementsBoundByIndex
                if let e = m.last(where: { $0.exists && $0.isHittable }) { return e }
            }
            usleep(300_000)
        } while Date() < end
        print("MISSING", label); return nil
    }
    @discardableResult func tap(_ label: String, _ wait: Double = 4) -> Bool {
        guard let e = find(label, wait) else { return false }
        e.tap(); sleep(1); return true
    }
    func seek(_ label: String) -> Bool {
        for _ in 0..<9 { if tap(label, 0.5) { return true }; app.swipeUp(velocity: .slow) }
        return false
    }
    let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
    func tree(_ a: XCUIApplication, _ name: String) { try? a.debugDescription.write(toFile: "/tmp/shots/\(String(format: "%02d", n))-\(name)-tree.txt", atomically: true, encoding: .utf8) }
    @discardableResult func press(_ a: XCUIApplication, _ label: String, _ wait: Double = 4) -> Bool {
        guard let e = find(label, in: a, wait) else { return false }
        e.tap(); sleep(2); return true
    }
    func wake() { for _ in 0..<4 { app.activate(); if app.wait(for: .runningForeground, timeout: 20) { break } }; sleep(3) }
    /// Adds the shortcut the way a person does, from the page.
    func test1Add() {
        continueAfterFailure = true; sleep(45)
        for _ in 0..<3 { n = 0; add(); wake(); if app.buttons["Lowkey Dying"].waitForExistence(timeout: 12) || app.navigationBars["Lowkey Dying"].exists { break }; safari.terminate(); sleep(5) }
        n = 15; shot("have")
    }
    func add() {
        wake(); tap("Continue", 3)
        safari.activate(); sleep(3); shot("safari-first"); press(safari, "Continue", 1)
        safari.open(URL(string: "https://lowkey-dying.pages.dev/iphone/")!); sleep(6); shot("tip"); tree(safari, "tip"); press(safari, "Close", 2); shot("page")
        for _ in 0..<4 { if press(safari, "Download Vampire", 1) { break }; safari.swipeUp(velocity: .slow) }
        shot("ask"); tree(safari, "ask"); press(safari, "Download", 3); sleep(4); shot("downloading"); tree(safari, "downloading")
        if !press(safari, "Downloads", 2) { press(safari, "Page Menu", 2); shot("menu"); tree(safari, "menu"); press(safari, "Downloads", 2) }
        shot("downloads"); tree(safari, "downloads")
        if !press(safari, "Lowkey Dying.shortcut", 2) { let c = safari.cells.matching(NSPredicate(format: "label CONTAINS 'Lowkey'")).firstMatch; if c.exists { c.tap() } }
        sleep(8)
        for _ in 0..<4 where app.state != .runningForeground {
            let c = safari.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Lowkey Dying' AND NOT label CONTAINS 'iPhone'")).allElementsBoundByIndex.last
            if let c, c.exists, c.isHittable { c.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
            sleep(12)
        }
        shot("opened"); tree(home, "opened"); wake(); shot("sheet"); for _ in 0..<8 { if tap("Add Shortcut", 8) { break }; wake() }; sleep(3); shot("added")
    }
    func test2New() {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 27 else { return }
        n = 20; continueAfterFailure = true
        wake(); tap("Add Shortcut", 2); sleep(2); shot("library")
        let tile = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Lowkey Dying'")).firstMatch
        if tile.waitForExistence(timeout: 2), !tile.label.contains("Menu") { tile.press(forDuration: 1.3); sleep(1); shot("held"); tap("Edit"); sleep(3) }
        else if !app.navigationBars["Lowkey Dying"].exists { tap("New Shortcut", 2); sleep(2) }
        shot("open"); tap("Editor", 3); sleep(1); shot("editor")
        tap("Automation", 3); sleep(1); shot("triggers"); _ = seek("Low Power Mode"); sleep(2); shot("picked")
        tap("Expand", 3); sleep(2); tap("Continue", 1); shot("options"); tap("info", 1); sleep(1); shot("info"); tap("Privacy", 1); shot("privacy"); tap("Done", 1); tap("close", 1); sleep(1); tap("BackButton", 2); sleep(6); shot("done"); tap("BackButton", 1); XCUIDevice.shared.press(.home); sleep(8)
    }
    func test3Old() {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion < 27 else { return }
        n = 20; continueAfterFailure = true
        wake(); shot("library"); if !app.tabBars.buttons["Automation"].exists { tap("BackButton"); sleep(2) }
        shot("home")
        for _ in 0..<4 { app.tabBars.buttons["Automation"].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap(); sleep(3); if !app.staticTexts["All Shortcuts"].exists { break } }
        shot("tab")
        if !tap("New Automation", 2) { tap("Add", 1) }
        sleep(1); shot("triggers"); app.swipeUp(velocity: .slow); shot("triggers2"); _ = seek("Charger"); sleep(1); shot("trigger")
        tap("Is Disconnected", 1); tap("Run Immediately", 1); shot("ticked"); tap("Next"); sleep(30); shot("next")
        let tile = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Lowkey Dying'")).firstMatch
        if tile.waitForExistence(timeout: 5) { tile.tap(); sleep(4) }
        shot("done")
    }
}
