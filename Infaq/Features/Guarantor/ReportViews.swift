import SwiftUI

/// Shared loader for the guarantor report routes (`zu`): only the case's guarantor, only in allowed states.
private struct ReportLoader<Content: View>: View {
    let id: String
    let title: String
    let allows: (CaseItem) -> Bool
    @ViewBuilder var content: (CaseItem) -> Content
    @Environment(AppState.self) private var app
    @State private var c: CaseItem?
    @State private var failed = false

    var body: some View {
        Group {
            if let c, c.guarantorUsername == app.user?.username, allows(c) { content(c) }
            else if c != nil {
                // Not allowed any more (e.g. already sent) → back to ضماناتي.
                Color.clear.onAppear { app.pop() }
            } else {
                Page(title: title, hideTabs: true) {
                    if failed {
                        EmptyStateCard(heading: "لم تصلنا الصفحة", message: "تأكّد من اتصالك. إن كتبت مسودّة فهي محفوظة على جهازك.",
                                       actionTitle: "جرّب مرة ثانية") { Task { await load() } }
                    } else {
                        VStack(alignment: .leading, spacing: 16) { Skeleton(height: 36, width: 160, radius: 7); Skeleton(height: 300, radius: Radius.card) }
                            .accessibilityElement().accessibilityLabel("نفتح التقرير")
                    }
                }
            }
        }
        .task { await load() }
    }
    private func load() async {
        failed = false
        do { c = try await app.services.cases.caseDetail(id: id) } catch { failed = true }
    }
}

/// Save-draft row (`Bu`).
private struct DraftRow: View {
    let saved: Bool?
    let save: () -> Void
    var body: some View {
        HStack(spacing: 12) {
            Button("احفظه مسودّة", action: save).font(Typo.body(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
            if let saved {
                Text(saved ? "حُفظت المسودّة على هذا الجهاز" : "هذا الجهاز لا يسمح بحفظ المسودّة")
                    .font(Typo.body(13)).foregroundStyle(Palette.faint).transition(.opacity)
            }
        }
        .animation(Motion.quick, value: saved)
    }
}

// MARK: - §21 Delivery report

struct DeliveryReportView: View {
    let id: String
    var body: some View {
        ReportLoader(id: id, title: "تقرير التسليم", allows: { $0.status == .delivering || ($0.track == .network && $0.status == .approved) }) { c in
            DeliveryForm(c: c)
        }
    }
}

private struct DeliveryForm: View {
    let c: CaseItem
    @Environment(AppState.self) private var app
    @State private var notes = ""
    @State private var receipt = ""
    @State private var date = Date()
    @State private var attempted = false
    @State private var failure: String?
    @State private var sending = false
    @State private var saved: Bool?
    @State private var sent = 0
    private var draft: Draft { Draft(key: "delivery:\(c.id)") }
    private var network: Bool { c.track == .network }
    private var notesError: String? { attempted && notes.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 ? "اكتب سطرًا على الأقل، ولو مختصرًا." : nil }

    var body: some View {
        Page(title: "تقرير التسليم", hideTabs: true) {
            HStack(spacing: 12) {
                network ? Chip("حالة شبكة") : Chip("اكتمل الجمع", tone: .gold)
                Text(verbatim: c.title + (network ? "" : " · \(Fmt.money(c.confirmedAmount)) د.ل"))
                    .font(Typo.body(15)).foregroundStyle(Palette.muted).monospacedDigit()
            }
            if let pill = duePill {
                Text(pill).font(Typo.body(14)).monospacedDigit()
                    .foregroundStyle(overdue ? Palette.clayInk : Palette.ink)
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Capsule().fill(overdue ? Color.clear : Palette.panel))
                    .overlay(Capsule().strokeBorder(overdue ? Palette.clay : .clear, lineWidth: 1))
            }
            if let failure { InlineAlert(text: failure) }
            VStack(alignment: .leading, spacing: 20) {
                InfaqTextArea(label: network ? "كيف قُضيت الحاجة؟" : "ماذا سلّمت؟", text: $notes, maxLength: 3000,
                              helper: network ? "بكلماتك: من ساعد، وماذا جرى، وما بقي إن بقي شيء." : "بكلماتك: لمن وصلت، وكيف، وما بقي إن بقي شيء.",
                              error: notesError)
                InfaqDateField(label: network ? "متى؟" : "تاريخ التسليم", date: $date)
                InfaqField(label: "رقم الإيصال (إن وُجد)", text: $receipt, helper: "كلمتك تكفي — لا صور لأهل الحالة أبدًا.")
                    .onChange(of: receipt) { _, v in if v.count > 60 { receipt = String(v.prefix(60)) } }
            }
            VStack(alignment: .leading, spacing: 12) {
                Button("أرسل تقرير التسليم") { Task { await send() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, size: .lg, fullWidth: true, loading: sending))
                DraftRow(saved: saved) { draft.save("notes", notes); draft.save("receipt", receipt); saved = true }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("من يقرأ هذا التقرير؟").font(Typo.display(19)).foregroundStyle(Palette.emph)
                Text("اللجنة والمدقّق والإدارة فقط. يظهر في السجل سطرًا واحدًا: «تقرير تسليم · موثّقة»، بلا تفاصيل.")
                    .font(Typo.body(15)).foregroundStyle(Palette.muted)
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
            AyahFrame(ayah: .nisa58)
        }
        .sensoryFeedback(.success, trigger: sent)
        .onAppear { notes = draft.load("notes"); receipt = draft.load("receipt") }
        .onChange(of: notes) { _, v in draft.save("notes", v) }      // autosave
        .onChange(of: receipt) { _, v in draft.save("receipt", v) }
        .animation(Motion.spring, value: failure)
    }

    private var overdue: Bool { (c.deliveryDueAt ?? .distantFuture) < .now }
    /// `Uu`
    private var duePill: String? {
        guard let due = c.deliveryDueAt else { return nil }
        if overdue { return "مضى الموعد — أرسله لتعود المساهمات لحالاتك" }
        let days = max(0, Int(due.timeIntervalSinceNow / 86_400))
        return days == 0 ? "اليوم آخر موعد للتقرير" : "أمامك \(Plural.w(days, Plural.day)) من 14 — على مهلك"
    }

    private func send() async {
        attempted = true
        guard notesError == nil else { return }
        guard app.isOnline else { failure = "لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — أرسله حين يعود الاتصال."; return }
        sending = true; defer { sending = false }
        do {
            try await app.services.guarantor.submitDelivery(caseId: c.id, notes: notes, deliveredOn: date,
                                                             receiptNumber: receipt.isEmpty ? nil : receipt)
            draft.discard(["notes", "receipt"]); sent += 1
            app.pop()
        } catch let e as ServiceError where e.status == 400 || e.status == 403 {
            failure = "تغيّرت حالة هذا التقرير. ارجع إلى ضماناتي وتأكّد."
        } catch {
            failure = "ما قدرنا نرسل التقرير — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز."
        }
    }
}

// MARK: - §22 Outcome report

struct OutcomeReportView: View {
    let id: String
    var body: some View {
        ReportLoader(id: id, title: "تقرير الأثر", allows: { $0.status == .resolved }) { c in OutcomeForm(c: c) }
    }
}

private struct OutcomeForm: View {
    let c: CaseItem
    @Environment(AppState.self) private var app
    @State private var story = ""
    @State private var attempted = false
    @State private var failure: String?
    @State private var sending = false
    @State private var saved: Bool?
    private var draft: Draft { Draft(key: "outcome:\(c.id)") }
    private var error: String? { attempted && story.trimmingCharacters(in: .whitespacesAndNewlines).count < 10 ? "اكتب سطرًا على الأقل، ولو مختصرًا." : nil }

    var body: some View {
        Page(title: "تقرير الأثر", hideTabs: true) {
            HStack(spacing: 12) {
                Chip("سُلّمت · موثّقة")
                Text(c.title).font(Typo.body(15)).foregroundStyle(Palette.muted)
            }
            if let failure { InlineAlert(text: failure) }
            InfaqTextArea(label: "ماذا تغيّر لأهل الحالة؟", text: $story, maxLength: 3000,
                          helper: "اكتب ما تغيّر في حياتهم، لا ما دفعناه. لا أسماء ولا أماكن دقيقة.", error: error)
            // Live preview of the archive card.
            VStack(alignment: .leading, spacing: 12) {
                Text("هكذا تظهر في أرشيف المكتملة").font(Typo.body(14)).foregroundStyle(Palette.faint)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(Fmt.month(DoneCard.ym(.now)) + (c.monthsActive.map { " · \(Plural.w($0, Plural.month))" } ?? ""))
                            .font(Typo.body(13)).foregroundStyle(Palette.faint)
                        Spacer()
                        Chip("مكتملة", tone: .gold)
                    }
                    Text(c.title).font(Typo.display(21)).foregroundStyle(Palette.ink)
                    let t = story.trimmingCharacters(in: .whitespacesAndNewlines)
                    Text(t.isEmpty ? "ما تكتبه يظهر هنا." : t).font(Typo.body(15)).foregroundStyle(t.isEmpty ? Palette.faint : Palette.muted)
                        .contentTransition(.opacity)
                    if let ref = c.deliveryReferenceCode {
                        Text(verbatim: "مرجع الإثبات: \u{2068}\(ref)\u{2069}").font(Typo.body(13)).foregroundStyle(Palette.faint)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 18).frame(maxWidth: .infinity, alignment: .leading).card()
                .animation(Motion.quick, value: story.isEmpty)
            }
            VStack(spacing: 8) {
                Button("أتممنا الحالة") { Task { await send() } }
                    .buttonStyle(InfaqButtonStyle(variant: .give, size: .lg, fullWidth: true, loading: sending))
                DraftRow(saved: saved) { draft.save("story", story); saved = true }
                Text("تراجعه اللجنة قبل نشره في الأرشيف.").font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            .frame(maxWidth: .infinity)
        }
        .onAppear { story = draft.load("story") }
        .onChange(of: story) { _, v in draft.save("story", v) }
        .animation(Motion.spring, value: failure)
    }

    private func send() async {
        attempted = true
        guard error == nil else { return }
        guard app.isOnline else { failure = "لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — أرسله حين يعود الاتصال."; return }
        sending = true; defer { sending = false }
        do {
            try await app.services.guarantor.submitOutcome(caseId: c.id, story: story)
            draft.discard(["story"])
            app.pop()
            app.ceremony = CeremonyRoute(id: c.id)   // → /cases/:id/complete
        } catch let e as ServiceError where e.status == 400 || e.status == 403 {
            failure = "تغيّرت حالة هذا التقرير. ارجع إلى ضماناتي وتأكّد."
        } catch {
            failure = "ما قدرنا نرسل التقرير — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز."
        }
    }
}
