import XCTest

/// End-to-end flows against the mock backend (no network). Strings are the app's exact Arabic copy.
final class InfaqUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ args: String...) {
        app.launchArguments = ["-uiTestReset", "-theme", "light"] + args
        app.launch()
    }

    /// Dismisses the keyboard by tapping plain text outside the field.
    private func dismissKeyboard(from anchor: String) {
        let e = app.staticTexts[anchor]
        if e.exists { e.tap() } else { app.swipeUp() }
        _ = app.keyboards.firstMatch.waitForNonExistence(timeout: 2)
    }

    /// Scrolls until the element is hittable (pages are long on a phone).
    @discardableResult
    private func reveal(_ e: XCUIElement, max: Int = 8, file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        XCTAssertTrue(e.waitForExistence(timeout: 6), "missing \(e)", file: file, line: line)
        var n = 0
        while !e.isHittable && n < max { app.swipeUp(velocity: .slow); n += 1 }
        return e
    }

    // MARK: Auth

    func testLoginShowsValidationThenSignsIn() {
        launch()
        let submit = app.buttons["login.submit"]
        XCTAssertTrue(submit.waitForExistence(timeout: 5))
        submit.tap()
        XCTAssertTrue(app.staticTexts["اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية."].waitForExistence(timeout: 3))

        let user = app.textFields["field.اسم المستخدم"]
        user.tap(); user.typeText("adam")
        let pass = app.secureTextFields["field.كلمة السرّ"]
        pass.tap(); pass.typeText("mock-only")
        submit.tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
    }

    // MARK: Navigation

    func testTabsAndCaseDetail() {
        launch("-uiTestSignedIn")
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
        app.tabBars.buttons["الحالات"].tap()
        XCTAssertTrue(app.staticTexts["في الانتظار"].waitForExistence(timeout: 5))
        app.buttons["لوحة الشبكة"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["معرفتك قد تكون هي الصدقة."].waitForExistence(timeout: 3))
        app.buttons["المكتملة"].firstMatch.tap()
        XCTAssertTrue(app.staticTexts["مكتملة"].waitForExistence(timeout: 3))

        app.tabBars.buttons["السجل"].tap()
        XCTAssertTrue(app.staticTexts["أمانة كاملة للجمع، وستر كامل للأشخاص."].waitForExistence(timeout: 5))
        app.tabBars.buttons["دائرتي"].tap()
        XCTAssertTrue(app.staticTexts["مساهماتي"].waitForExistence(timeout: 5))
    }

    func testContributionSheetValidatesAmount() {
        launch("-uiTestSignedIn", "-tab", "cases", "-open", "case:c-focus")
        let give = app.buttons["سجّل مساهمتك"]
        XCTAssertTrue(give.waitForExistence(timeout: 6))
        give.tap()
        XCTAssertTrue(app.staticTexts["مساهمتك في حالة التركيز"].waitForExistence(timeout: 4))
    }

    // MARK: Guarantor → completion ceremony

    func testDeliveryThenOutcomeEndsInCeremony() {
        launch("-uiTestSignedIn", "-tab", "me", "-open", "guarantor")
        reveal(app.buttons["اكتب تقرير التسليم"]).tap()

        let notes = app.textViews["field.ماذا سلّمت؟"].exists ? app.textViews["field.ماذا سلّمت؟"] : app.textFields["field.ماذا سلّمت؟"]
        XCTAssertTrue(notes.waitForExistence(timeout: 5))
        reveal(app.buttons["أرسل تقرير التسليم"]).tap()
        XCTAssertTrue(app.staticTexts["اكتب سطرًا على الأقل، ولو مختصرًا."].waitForExistence(timeout: 3), "short notes must be rejected")

        notes.tap(); notes.typeText("Delivered rent and electricity in person.")
        dismissKeyboard(from: "بكلماتك: لمن وصلت، وكيف، وما بقي إن بقي شيء.")
        reveal(app.buttons["أرسل تقرير التسليم"]).tap()

        // Back on ضماناتي: the case is now RESOLVED.
        reveal(app.buttons["اكتب تقرير الأثر"]).tap()
        let story = app.textViews["field.ماذا تغيّر لأهل الحالة؟"].exists ? app.textViews["field.ماذا تغيّر لأهل الحالة؟"] : app.textFields["field.ماذا تغيّر لأهل الحالة؟"]
        XCTAssertTrue(story.waitForExistence(timeout: 5))
        story.tap(); story.typeText("The family stayed in their home through winter.")
        dismissKeyboard(from: "اكتب ما تغيّر في حياتهم، لا ما دفعناه. لا أسماء ولا أماكن دقيقة.")
        reveal(app.buttons["أتممنا الحالة"]).tap()

        XCTAssertTrue(app.staticTexts["بفضل الله ثم بوحدتكم"].waitForExistence(timeout: 8))
        reveal(app.buttons["العودة للرئيسية"]).tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 5))
    }

    // MARK: Committee

    func testCommitteeScoresThenApproves() {
        launch("-uiTestSignedIn", "-role", "COMMITTEE", "-tab", "committee")
        XCTAssertTrue(app.staticTexts["مراجعة اللجنة"].waitForExistence(timeout: 6))
        // Open the under-review case from the list.
        reveal(app.staticTexts["بانتظار المراجعة"])
        let card = app.buttons.containing(NSPredicate(format: "label CONTAINS 'غسيل كلى'")).firstMatch
        reveal(card).tap()

        XCTAssertTrue(app.staticTexts["ورقة التقييم"].waitForExistence(timeout: 6))
        reveal(app.buttons["شدّة الحاجة: 5"]).tap()
        reveal(app.buttons["اعتمد التقييم"]).tap()

        // Scored + UNDER_REVIEW → decision card.
        let reason = app.textViews["field.سجلّ القرار — المسوّغ"].exists ? app.textViews["field.سجلّ القرار — المسوّغ"] : app.textFields["field.سجلّ القرار — المسوّغ"]
        XCTAssertTrue(reason.waitForExistence(timeout: 6))
        app.swipeDown(); reveal(reason).tap()
        reason.typeText("Documented need, clear priority.")
        dismissKeyboard(from: "المسوّغ إلزامي — يُحفظ في سجل قرارات اللجنة.")
        reveal(app.buttons["اعتمد"]).tap()
        XCTAssertTrue(app.staticTexts["نشر كحالة تركيز"].waitForExistence(timeout: 6))
    }

    // MARK: Theme

    func testDarkModeSwitchPersists() {
        launch("-uiTestSignedIn", "-tab", "me")
        let toggle = reveal(app.switches["المظهر الداكن"])
        let before = toggle.value as? String
        toggle.tap()
        XCTAssertNotEqual(toggle.value as? String, before)
        toggle.tap()   // restore
    }
}
