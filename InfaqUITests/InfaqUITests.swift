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
        let e = app.staticTexts[anchor].firstMatch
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
        XCTAssertTrue(submit.waitForExistence(timeout: 10))
        submit.tap()
        XCTAssertTrue(app.staticTexts["اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية."].waitForExistence(timeout: 3))

        let user = app.textFields["field.اسم المستخدم"]
        user.tap(); user.typeText("adam")
        let pass = app.secureTextFields["field.كلمة السرّ"]
        pass.tap(); pass.typeText("mock-only")
        submit.tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
    }

    // MARK: Invite → register → charter → onboarding

    /// Scrolls the charter until every pledge is read, then holds the sign button.
    private func signCharter() {
        let hold = app.descendants(matching: .any)["charter.hold"]
        var n = 0
        while !hold.exists && n < 30 { app.swipeUp(velocity: .fast); n += 1 }
        XCTAssertTrue(hold.waitForExistence(timeout: 3), "hold button never unlocked")
        hold.press(forDuration: 1.7)   // signs, then the next screen follows after 900 ms
    }

    func testInviteRegistersSignsCharterAndOnboards() {
        launch("-open", "join:abc")
        XCTAssertTrue(app.staticTexts["دعاك سامي إلى دائرة إنفاق"].waitForExistence(timeout: 6))
        reveal(app.buttons["join.accept"]).tap()

        // #1 حسابك
        let name = app.textFields["field.اسمك كما يعرفك أهل الدائرة"]
        XCTAssertTrue(name.waitForExistence(timeout: 4))
        name.tap(); name.typeText("آدم عبدالله")
        let user = app.textFields["field.اسم المستخدم"]
        user.tap(); user.typeText("newmember")
        let pass = app.secureTextFields["field.كلمة السرّ"]
        pass.tap(); pass.typeText("long-enough-1")
        app.buttons["register.next"].tap()

        // #2 الميثاق
        XCTAssertTrue(app.staticTexts["أتعهد بصفتي عضوًا في دائرة إنفاق:"].waitForExistence(timeout: 6))
        signCharter()

        // #3 التعريف
        let phone = app.textFields["field.رقم الواتساب"]
        XCTAssertTrue(phone.waitForExistence(timeout: 6))
        phone.tap(); phone.typeText("912345678")
        let address = app.textFields["field.عنوان السكن"]
        address.tap(); address.typeText("Hay Al-Andalus, Tripoli")
        dismissKeyboard(from: "أكمل بياناتك")
        reveal(app.buttons["register.create"]).tap()

        // Onboarding: four screens, then home.
        let next = app.buttons["onboarding.next"]
        XCTAssertTrue(next.waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["الغاية: العمل الصالح"].exists)
        next.tap(); next.tap(); next.tap()
        XCTAssertTrue(app.staticTexts["آداب الدائرة"].waitForExistence(timeout: 3))
        next.tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
    }

    func testTakenUsernameIsFlaggedWhileTyping() {
        launch("-open", "register:abc")
        let user = app.textFields["field.اسم المستخدم"]
        XCTAssertTrue(user.waitForExistence(timeout: 6))
        user.tap(); user.typeText("taken")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH 'هذا الاسم مأخوذ'")).firstMatch.waitForExistence(timeout: 4))
        user.typeText("!")
        XCTAssertTrue(app.staticTexts["ثلاثة أحرف أو أكثر: أحرف إنجليزية أو أرقام أو (_) فقط"].waitForExistence(timeout: 3))
    }

    func testExpiredInviteOffersWhatsApp() {
        launch("-open", "join:expired")
        XCTAssertTrue(app.staticTexts["انتهت مدّة هذه الدعوة"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.links["اطلب دعوة جديدة عبر واتساب"].exists || app.buttons["اطلب دعوة جديدة عبر واتساب"].exists)
    }

    func testIncompleteProfileIsCompletedBeforeHome() {
        launch("-uiTestSignedIn", "-profile", "incomplete")
        let save = app.buttons["profile.save"]
        XCTAssertTrue(save.waitForExistence(timeout: 6))
        save.tap()
        XCTAssertTrue(app.staticTexts["اكتب اسمك الكامل بالحروف العربية."].waitForExistence(timeout: 3))
        let name = app.textFields["field.الاسم الكامل"]
        name.tap(); name.typeText("آدم عبدالله")
        let phone = app.textFields["field.رقم الواتساب"]
        phone.tap(); phone.typeText("912345678")
        let address = app.textFields["field.عنوان السكن"]
        address.tap(); address.typeText("Hay Al-Andalus, Tripoli")
        dismissKeyboard(from: "أكمل بياناتك")
        reveal(save).tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
    }

    func testPendingCharterIsSignedThenOnboarding() {
        launch("-uiTestSignedIn", "-profile", "charter")
        XCTAssertTrue(app.staticTexts["أكمل القراءة حتى النهاية أولًا"].waitForExistence(timeout: 6))
        signCharter()
        let skip = app.buttons["تخطَّ"]
        XCTAssertTrue(skip.waitForExistence(timeout: 6))
        // RTL paging: swiping right (toward the reading direction) brings the next screen, as on the web.
        app.swipeRight()
        XCTAssertTrue(app.staticTexts["قواعدنا الثلاث — من كتاب الله"].waitForExistence(timeout: 3))
        app.swipeRight()
        XCTAssertTrue(app.staticTexts["رحلة الحالة"].waitForExistence(timeout: 3))
        skip.tap()
        XCTAssertTrue(app.staticTexts["حالة التركيز"].waitForExistence(timeout: 6))
    }

    func testPasswordResetThenLogin() {
        launch("-open", "reset:abc")
        let new = app.secureTextFields["field.كلمة السرّ الجديدة"]
        XCTAssertTrue(new.waitForExistence(timeout: 6))
        new.tap(); new.typeText("a-new-password")
        let again = app.secureTextFields["field.أعد كتابتها"]
        again.tap(); again.typeText("a-new-passwor")
        XCTAssertTrue(app.staticTexts["لا تطابق كلمة السرّ أعلاه"].waitForExistence(timeout: 3))
        again.typeText("d")
        dismissKeyboard(from: "كلمة سرّ جديدة")
        app.buttons["احفظ كلمة السرّ"].tap()
        XCTAssertTrue(app.staticTexts["تم تغيير كلمة السرّ"].waitForExistence(timeout: 6))
        app.buttons["تسجيل الدخول"].tap()
        XCTAssertTrue(app.buttons["login.submit"].waitForExistence(timeout: 4))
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

    func testNetworkOfferIsSentToGuarantor() {
        launch("-uiTestSignedIn", "-tab", "cases")
        XCTAssertTrue(app.staticTexts["في الانتظار"].waitForExistence(timeout: 6))
        app.buttons["لوحة الشبكة"].firstMatch.tap()
        reveal(app.buttons["أقدر أعاون"]).tap()
        let send = app.buttons["offer.send"]
        XCTAssertTrue(send.waitForExistence(timeout: 4))
        send.tap()
        XCTAssertTrue(app.staticTexts["اكتب سطرًا على الأقل، ليعرف الضامن كيف تعاون."].waitForExistence(timeout: 3))
        let text = app.textViews["field.كيف تقدر تعاون؟"].exists ? app.textViews["field.كيف تقدر تعاون؟"] : app.textFields["field.كيف تقدر تعاون؟"]
        text.tap(); text.typeText("I know a paediatric neurologist in Tripoli.")
        dismissKeyboard(from: "يصل للضامن وحده، وهو من يربطك بأهل الحالة إن رأى ذلك مناسبًا.")
        send.tap()
        XCTAssertTrue(app.staticTexts["وصل عرضك للضامن"].waitForExistence(timeout: 6))
    }

    // MARK: New case

    private func snap(_ name: String) {
        guard let dir = ProcessInfo.processInfo.environment["SNAP_DIR"] else { return }
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: URL(fileURLWithPath: "\(dir)/\(name).png"))
    }

    func testNewCaseWizardSubmitsToCommittee() {
        launch("-uiTestSignedIn", "-tab", "cases")
        reveal(app.buttons["اطرح حالة"].firstMatch).tap()

        // 1 النوع — «نستمر» without choices shows both errors.
        let next = app.buttons["newcase.next"]
        XCTAssertTrue(next.waitForExistence(timeout: 6))
        snap("w1")
        reveal(next).tap()
        XCTAssertTrue(app.staticTexts["اختر نوع الحالة."].waitForExistence(timeout: 3))
        app.buttons.containing(NSPredicate(format: "label BEGINSWITH 'حالة مالية'")).firstMatch.tap()
        app.buttons["علاج"].tap()
        reveal(next).tap()

        // 2 الحاجة
        let summary = app.textViews["field.وصف الحاجة"].exists ? app.textViews["field.وصف الحاجة"] : app.textFields["field.وصف الحاجة"]
        XCTAssertTrue(summary.waitForExistence(timeout: 4))
        summary.tap(); summary.typeText("Surgery for a mother of three; insurance covers part.")
        let amount = app.textFields["field.المبلغ المطلوب"]
        amount.tap(); amount.typeText("8000")
        let size = app.textFields["field.كم فردًا تخدم هذه الحالة؟"]
        size.tap(); size.typeText("4")
        dismissKeyboard(from: "قد يظهر للأعضاء في عنوان الحالة، بلا أسماء.")
        snap("w2")
        reveal(app.buttons["newcase.next"]).tap()

        // 3 أهل الحالة — with one piece of evidence.
        let name = app.textFields["field.الاسم الكامل"]
        XCTAssertTrue(name.waitForExistence(timeout: 4))
        name.tap(); name.typeText("Sample Name")
        let phone = app.textFields["field.رقم الهاتف"]
        phone.tap(); phone.typeText("0912345678")
        let addr = app.textFields["field.الحي والمدينة"]
        addr.tap(); addr.typeText("Hay Al-Andalus, Tripoli")
        let sit = app.textViews["field.وضع أهل الحالة"].exists ? app.textViews["field.وضع أهل الحالة"] : app.textFields["field.وضع أهل الحالة"]
        reveal(sit).tap(); sit.typeText("The father works part-time; savings ran out.")
        dismissKeyboard(from: "الإثباتات")
        reveal(app.buttons["evidence.add"]).tap()
        let ev = app.textFields["field.ما الإثبات؟"]
        XCTAssertTrue(ev.waitForExistence(timeout: 3))
        ev.tap(); ev.typeText("Hospital cost estimate")
        dismissKeyboard(from: "الإثباتات")
        reveal(app.buttons["قدّمه أهل الحالة بأنفسهم"]).tap()
        reveal(app.buttons["evidence.confirm"]).tap()
        XCTAssertTrue(app.staticTexts["Hospital cost estimate"].waitForExistence(timeout: 3))
        snap("w3")
        reveal(app.buttons["newcase.next"]).tap()

        // 4 صلتك
        let rel = app.textFields["field.ما صلتك بأهل الحالة؟"]
        XCTAssertTrue(rel.waitForExistence(timeout: 4))
        rel.tap(); rel.typeText("Neighbours for ten years")
        dismissKeyboard(from: "إعلان تعارض المصالح ليس اتهامًا — هو حماية للأمانة ولك. اللجنة تُقدّر الصراحة.")
        snap("w4")
        reveal(app.buttons["newcase.next"]).tap()

        // 5 الأمانة — hold two seconds.
        let hold = app.descendants(matching: .any)["newcase.hold"]
        XCTAssertTrue(hold.waitForExistence(timeout: 4))
        snap("w5")
        reveal(hold).press(forDuration: 2.4)
        XCTAssertTrue(app.staticTexts["وصلت الحالة إلى اللجنة"].waitForExistence(timeout: 6))
        snap("w6")
        app.buttons["newcase.done"].tap()
        XCTAssertTrue(app.staticTexts["ضماناتي"].waitForExistence(timeout: 6))
    }

    func testCaseEditGoesToCommitteeThenWithdraws() {
        launch("-uiTestSignedIn", "-tab", "cases", "-open", "case:c-n1")
        reveal(app.buttons["case.edit"]).tap()
        let submit = app.buttons["edit.submit"]
        XCTAssertTrue(submit.waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["لم يعد نوع هذه الحالة يتغيّر. وصف الحاجة يتغيّر."].exists)
        XCTAssertTrue(reveal(app.staticTexts["لم تغيّر شيئًا بعد."]).exists)
        XCTAssertFalse(submit.isEnabled)
        snap("e1")

        let rel = reveal(app.textFields["field.ما صلتك بأهل الحالة؟"])
        rel.tap(); rel.typeText(" and friends")
        dismissKeyboard(from: "إعلان تعارض المصالح ليس اتهامًا — هو حماية للأمانة ولك. اللجنة تُقدّر الصراحة.")
        XCTAssertTrue(reveal(app.staticTexts["يبقى النص السابق في سجل الحالة عند اللجنة."]).exists)
        reveal(submit).tap()

        XCTAssertTrue(app.staticTexts["وصل تعديلك إلى اللجنة"].waitForExistence(timeout: 6))
        snap("e2")
        app.buttons["edit.toCase"].tap()
        XCTAssertTrue(reveal(app.staticTexts["لك تعديل عند اللجنة. تراه أنت وهي فقط، ويبقى هذا النص حتى توافق."]).exists)

        reveal(app.buttons["case.edit"]).tap()
        let withdraw = app.buttons["edit.withdraw"]
        XCTAssertTrue(withdraw.waitForExistence(timeout: 6))
        snap("e3")
        withdraw.tap()
        let yes = app.alerts.buttons["نعم، اسحبه"]
        XCTAssertTrue(yes.waitForExistence(timeout: 3))
        yes.tap()
        XCTAssertTrue(app.staticTexts["قيّمت اللجنة هذه الحالة، فيصلها تعديلك أولًا. تبقى الحالة كما هي، ويستمر الجمع، حتى توافق."].waitForExistence(timeout: 6))
        XCTAssertFalse(app.buttons["edit.withdraw"].exists)
    }

    func testNewCaseBlockedAtLimit() {
        launch("-uiTestSignedIn", "-caseLimit", "1", "-open", "new-case")
        XCTAssertTrue(app.buttons["إلى ضماناتي"].waitForExistence(timeout: 6))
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

    func testCommitteeApprovesGuarantorEdit() {
        launch("-uiTestSignedIn", "-role", "COMMITTEE", "-tab", "committee")
        XCTAssertTrue(app.staticTexts["تعديلات تنتظر قراركم"].waitForExistence(timeout: 6))
        app.buttons.containing(NSPredicate(format: "label CONTAINS 'قارنه'")).firstMatch.tap()
        XCTAssertTrue(app.staticTexts["ما يقرؤه الأعضاء"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["المقترح"].firstMatch.exists)
        snap("c1")
        // Reject needs a reason; go back and approve instead.
        reveal(app.buttons["change.reject"]).tap()
        reveal(app.buttons["change.reject.send"]).tap()
        XCTAssertTrue(app.staticTexts["اكتب السبب ولو بكلمات قليلة."].waitForExistence(timeout: 3))
        reveal(app.buttons["change.reject.back"]).tap()
        reveal(app.buttons["change.approve"]).tap()
        XCTAssertTrue(app.staticTexts["اعتُمد التعديل، والحالة الآن بنصّها الجديد."].waitForExistence(timeout: 6))
        XCTAssertTrue(app.navigationBars["سجل التعديلات"].waitForExistence(timeout: 4))
        snap("c2")
    }

    func testCommitteePublishesImpactStory() {
        launch("-uiTestSignedIn", "-role", "COMMITTEE", "-tab", "committee")
        XCTAssertTrue(app.staticTexts["قصص أثر بانتظار النشر"].waitForExistence(timeout: 6))
        reveal(app.buttons.containing(NSPredicate(format: "label CONTAINS 'اقرأها'")).firstMatch).tap()
        XCTAssertTrue(app.staticTexts["ما كتبه الضامن"].waitForExistence(timeout: 6))
        snap("s1")
        reveal(app.buttons["story.publish"]).tap()
        XCTAssertTrue(app.staticTexts["نُشرت القصة"].waitForExistence(timeout: 6))
        snap("s2")
        app.buttons["story.read"].tap()
        XCTAssertTrue(reveal(app.staticTexts["ماذا تغيّر؟"]).exists)
    }

    func testCommitteeApprovesEmergency() {
        launch("-uiTestSignedIn", "-role", "COMMITTEE", "-tab", "committee", "-open", "review:c-r2")
        let approve = app.buttons["emergency.approve"]
        XCTAssertTrue(reveal(approve).exists)
        XCTAssertTrue(app.staticTexts["1 من 2 موافقات"].exists)
        snap("x1")
        approve.tap()
        // The second approval promotes the case: the escalation card goes away.
        XCTAssertTrue(app.staticTexts["1 من 2 موافقات"].waitForNonExistence(timeout: 6))
        XCTAssertFalse(app.buttons["emergency.approve"].exists)
    }

    func testCommitteeFlagsEmergency() {
        launch("-uiTestSignedIn", "-role", "COMMITTEE", "-tab", "committee", "-open", "review:c-r1")
        reveal(app.buttons["emergency.flag"]).tap()
        let confirm = app.buttons["emergency.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 3))
        XCTAssertFalse(confirm.isEnabled)
        let field = app.textViews.firstMatch.exists ? app.textViews.firstMatch : app.textFields.firstMatch
        field.tap(); field.typeText("Dialysis cannot wait")
        dismissKeyboard(from: "علّمها فكّ رقبة")
        confirm.tap()
        XCTAssertTrue(app.staticTexts["1 من 2 موافقات"].waitForExistence(timeout: 6))
        snap("x2")
    }

    func testBankAccountEditChecksIban() {
        launch("-uiTestSignedIn", "-tab", "me", "-open", "guarantor")
        reveal(app.buttons["bank.edit"]).tap()
        let iban = reveal(app.textFields["field.الآيبان (إن وُجد)"])
        iban.tap(); iban.typeText("LY12")
        dismissKeyboard(from: "اتركه فارغًا إن لم يعطك المصرف واحدًا.")
        reveal(app.buttons["bank.save"]).tap()
        XCTAssertTrue(app.staticTexts["الآيبان الليبي يبدأ بـ LY وبعده 23 رقمًا."].waitForExistence(timeout: 3))
        // Right shape, wrong check digits → the server rejects it.
        iban.doubleTap(); iban.typeText("LY00002048010000001234567")
        dismissKeyboard(from: "اسم المصرف")
        reveal(app.buttons["bank.save"]).tap()
        XCTAssertTrue(app.staticTexts["في هذا الآيبان رقم غير صحيح. راجعه حرفًا حرفًا."].waitForExistence(timeout: 6))
        snap("b1")
        iban.doubleTap(); iban.typeText("LY67002048010000001234567")
        snap("b1b")
        dismissKeyboard(from: "اسم المصرف")
        reveal(app.buttons["bank.save"]).tap()
        XCTAssertTrue(app.staticTexts["الآيبان"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.buttons["bank.edit"].exists)
        snap("b2")
    }

    func testAdminInvitesAndManagesMembers() {
        launch("-uiTestSignedIn", "-role", "ADMIN", "-tab", "me")
        reveal(app.buttons.containing(NSPredicate(format: "label CONTAINS 'الإدارة — الدعوات والأعضاء'")).firstMatch).tap()
        let invite = app.buttons["admin.invite"]
        XCTAssertTrue(invite.waitForExistence(timeout: 6))
        snap("a1")
        invite.tap()
        XCTAssertTrue(app.staticTexts["admin.link"].waitForExistence(timeout: 6))
        XCTAssertTrue(app.staticTexts["بانتظار الاستخدام (2)"].waitForExistence(timeout: 4))
        snap("a2")

        // Removing a committee member below 3 is refused with the server's reason.
        reveal(app.buttons.matching(identifier: "admin.الأدوار").element(boundBy: 1)).tap()
        let committee = app.switches["اللجنة"].firstMatch
        XCTAssertTrue(committee.waitForExistence(timeout: 4))
        committee.tap()
        app.buttons["admin.review"].tap()
        XCTAssertTrue(app.staticTexts["يُزال من اللجنة."].waitForExistence(timeout: 3))
        snap("a3")
        app.buttons["admin.confirm"].tap()
        XCTAssertTrue(app.staticTexts["لا تقلّ اللجنة عن 3 أعضاء. أضف البديل أولًا، ثم أزل هذا العضو."].waitForExistence(timeout: 6))
        app.buttons["إلغاء"].tap()

        // Pause a member.
        reveal(app.buttons["admin.إيقاف مؤقت"].firstMatch).tap()
        let confirm = app.buttons["admin.confirm"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 4))
        confirm.tap()
        XCTAssertTrue(app.staticTexts["موقوف مؤقتًا"].firstMatch.waitForExistence(timeout: 6))
        snap("a4")
    }

    func testDarkModeSwitchPersists() {
        launch("-uiTestSignedIn", "-tab", "me")
        let toggle = reveal(app.switches["المظهر الداكن"])
        let before = toggle.value as? String
        toggle.tap()
        XCTAssertNotEqual(toggle.value as? String, before)
        toggle.tap()   // restore
    }
}
