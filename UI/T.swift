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
        continueAfterFailure = true
        wake(); tap("Continue", 3)
        safari.activate(); sleep(3); shot("safari-first"); press(safari, "Continue", 1)
        safari.open(URL(string: "https://lowkey-dying.pages.dev/iphone/")!); sleep(6); shot("tip"); tree(safari, "tip"); press(safari, "Close", 2); shot("page")
        for _ in 0..<4 { if press(safari, "Download Vampire", 1) { break }; safari.swipeUp(velocity: .slow) }
        shot("ask"); tree(safari, "ask"); press(safari, "Download", 3); sleep(4); shot("downloading"); tree(safari, "downloading")
        if !press(safari, "Downloads", 2) { press(safari, "Page Menu", 2); shot("menu"); tree(safari, "menu"); press(safari, "Downloads", 2) }
        shot("downloads"); tree(safari, "downloads")
        if !press(safari, "Lowkey Dying.shortcut", 2) { let c = safari.cells.matching(NSPredicate(format: "label CONTAINS 'Lowkey'")).firstMatch; if c.exists { c.tap() } }
        sleep(8); shot("opened"); tree(home, "opened"); wake(); shot("sheet"); tap("Add Shortcut", 4); sleep(2); shot("added")
    }
    /// iOS 27: the trigger lives inside the shortcut.
    func test2New() {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 27 else { return }
        continueAfterFailure = true
        wake(); tap("Continue", 1); shot("library")
        let tile = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Lowkey Dying'")).firstMatch
        if tile.waitForExistence(timeout: 2) { tile.press(forDuration: 1.3); sleep(1); shot("held"); tap("Edit"); sleep(2) } else { tap("New Shortcut", 2); sleep(2) }
        shot("open"); tap("Editor", 3); sleep(1); shot("editor")
        if !tap("Automation", 3) { app.swipeUp(); tap("Automation", 2) }
        sleep(1); shot("triggers"); let ok = seek("Charger"); sleep(1); shot("charger-\(ok)")
        for l in ["Show More", "Show Details", "Expand", "Disclosure", "chevron.right.circle", "Forward"] { if tap(l, 0.4) { break } }
        shot("options"); tap("BackButton", 1); sleep(2); shot("done")
    }
    /// iOS 26 and older: the Automation tab.
    func test3Old() {
        guard ProcessInfo.processInfo.operatingSystemVersion.majorVersion < 27 else { return }
        continueAfterFailure = true
        wake(); tap("Continue", 1); shot("library"); tap("Automation"); shot("tab")
        if !tap("New Automation", 2) { tap("Add", 1) }
        sleep(1); shot("triggers"); let ok = seek("Charger"); sleep(1); shot("charger-\(ok)")
        tap("Is Disconnected", 1); tap("Run Immediately", 1); shot("ticked"); tap("Next"); sleep(1); shot("next")
        let tile = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Lowkey Dying'")).firstMatch
        if tile.waitForExistence(timeout: 2) { tile.tap(); sleep(2) }
        shot("done")
    }
}
