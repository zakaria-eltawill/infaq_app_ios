import XCTest

/// Captures the iOS side of the fidelity side-by-sides (`tools/fidelity/compose.swift` pairs them with
/// the web captures). Runs only with `FIDELITY_DIR` set, so it stays out of the normal test run.
final class FidelityCaptures: XCTestCase {
    private let app = XCUIApplication()

    private func capture(_ name: String, _ args: [String], wait: String? = nil, then: (() -> Void)? = nil) throws {
        let dir = try XCTUnwrap(ProcessInfo.processInfo.environment["FIDELITY_DIR"])
        app.launchArguments = ["-uiTestReset", "-theme", "light"] + args
        app.launch()
        if let wait { XCTAssertTrue(app.staticTexts[wait].firstMatch.waitForExistence(timeout: 10), "\(name): \(wait)") }
        else { Thread.sleep(forTimeInterval: 3) }
        then?()
        Thread.sleep(forTimeInterval: 1.6)   // let rise-in animations settle
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(dir)/\(name).png"))
        app.terminate()
    }

    func testCaptureInvalidLinks() throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["FIDELITY_DIR"] == nil, "set FIDELITY_DIR to capture")
        try capture("join_token", ["-open", "join:unknown"])
        try capture("register_token", ["-open", "register:unknown"])
        try capture("reset_token", ["-open", "reset:expired"])
    }

    func testCaptureAll() throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["FIDELITY_DIR"] == nil, "set FIDELITY_DIR to capture")
        let signedIn = ["-uiTestSignedIn"]
        try capture("login", [])
        try capture("join_token", ["-open", "join:unknown"])
        try capture("register_token", ["-open", "register:unknown"])
        try capture("reset_token", ["-open", "reset:expired"])
        try capture("onboarding", signedIn + ["-open", "onboarding"])
        try capture("charter", signedIn + ["-profile", "charter"])
        try capture("complete-profile", signedIn + ["-profile", "incomplete"])
        try capture("home", signedIn, wait: "حالة التركيز")
        try capture("cases", signedIn + ["-tab", "cases"], wait: "في الانتظار")
        try capture("cases_network", signedIn + ["-tab", "cases"], wait: "في الانتظار") { self.app.buttons["لوحة الشبكة"].firstMatch.tap() }
        try capture("cases_done", signedIn + ["-tab", "cases"], wait: "في الانتظار") { self.app.buttons["المكتملة"].firstMatch.tap() }
        try capture("cases_id", signedIn + ["-tab", "cases", "-open", "case:c-focus"])
        try capture("cases_id_edit", signedIn + ["-tab", "me", "-open", "edit:c-g1"])
        try capture("cases_new", signedIn + ["-open", "new-case"])
        try capture("ledger", signedIn + ["-tab", "ledger"])
        try capture("me", signedIn + ["-tab", "me"])
        try capture("notifications", signedIn + ["-open", "notifications"])
        try capture("guarantor", signedIn + ["-tab", "me", "-open", "guarantor"])
        try capture("committee", signedIn + ["-role", "COMMITTEE", "-tab", "committee"], wait: "مراجعة اللجنة")
        try capture("committee_cases_id", signedIn + ["-role", "COMMITTEE", "-tab", "committee", "-open", "review:c-r1"])
    }
}
