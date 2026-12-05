import SwiftUI

/// `/cases/:id/edit` (`Kc`): the guarantor edits the case's text. Before the committee evaluates the case
/// the edit is saved directly; after, it waits for the committee's approval (and can be withdrawn).
struct CaseEditView: View {
    let id: String
    @Environment(AppState.self) private var app
    private enum Failure { case missing, error }
    @State private var state: CaseContent?
    @State private var failure: Failure?
    @State private var saved = false
    @State private var loads = 0

    var body: some View {
        Group {
            if let state, state.canEdit, !saved, failure == nil {
                CaseEditForm(state: state, userId: app.user?.id ?? "", reload: { await load() }, onSaved: { new in
                    withAnimation(Motion.spring) { self.state = new; saved = true }
                })
                .id(loads)   // a reload starts the form over from the fresh text
            } else {
                Page(title: "تعديل الحالة", hideTabs: true) {
                    if saved, let state {
                        CaseEditSaved(pending: state.pending != nil) { toCase() }
                    } else if failure == .missing {
                        EmptyStateCard(heading: "لا تعديل هنا", message: "يعدّل الحالة ضامنها وحده.", actionTitle: "إلى الحالات") {
                            app.paths[app.tab] = []; app.select(.cases)
                        }
                    } else if failure == .error {
                        EmptyStateCard(heading: "لم تصلنا الحالة", message: "تأكّد من اتصالك، ثم جرّب مرة ثانية.", actionTitle: "جرّب مرة ثانية") {
                            Task { await load() }
                        }
                    } else if state != nil {
                        EmptyStateCard(heading: "لم تُقبل هذه الحالة",
                                       message: "ما رفضته اللجنة لا يُعدَّل. اقرأ سببها، ثم اطرح الحالة من جديد إن تغيّر الأمر.",
                                       actionTitle: "اقرأ السبب") { toCase() }
                    } else {
                        VStack(alignment: .leading, spacing: 16) {
                            Skeleton(height: 90, radius: Radius.card); Skeleton(height: 260, radius: Radius.card); Skeleton(height: 180, radius: Radius.card)
                        }
                        .accessibilityElement().accessibilityLabel("نفتح الحالة")
                    }
                }
            }
        }
        .animation(Motion.spring, value: saved)
        .task { await load() }
    }

    private func load() async {
        failure = nil
        do {
            state = try await app.services.cases.content(caseId: id)
            loads += 1
        } catch let e as ServiceError where e.status == 404 || e.status == 400 {
            failure = .missing
        } catch {
            failure = .error
        }
    }

    /// `navigate(/cases/:id, {replace: true})`: back to the case page, without the editor left in history.
    private func toCase() {
        var p = app.paths[app.tab] ?? []
        if !p.isEmpty { p.removeLast() }
        if p.last != .caseDetail(id) { p.append(.caseDetail(id)) }
        app.paths[app.tab] = p
    }
}

// MARK: - Form (`Wc`)

private struct CaseEditForm: View {
    let state: CaseContent
    let reload: () async -> Void
    let onSaved: (CaseContent) -> Void
    @Environment(AppState.self) private var app
    private let key: String
    private let initial: CaseDraft
    @State private var draft: CaseDraft
    @State private var attempted = false
    @State private var sending = false
    @State private var error: String?
    @State private var stale = false
    @State private var askWithdraw = false
    @State private var withdrawFailed = false
    @State private var withdrawing = false
    @State private var shake = 0

    init(state: CaseContent, userId: String, reload: @escaping () async -> Void, onSaved: @escaping (CaseContent) -> Void) {
        self.state = state; self.reload = reload; self.onSaved = onSaved
        let o = state.pending?.content ?? state.content
        initial = o
        key = "edit:\(userId):\(state.caseId):\(state.version):\(state.pending?.id ?? "")"
        _draft = State(initialValue: CaseEditDraftStore.load(key) ?? o)
    }

    private var base: CaseDraft { state.content }
    private var allProblems: [String: String] {
        var x = draft.editProblems(base: base)
        if x["amount"] == nil, draft.track == .financial, (Double(draft.amount) ?? 0) < state.confirmedAmount {
            x["amount"] = "وصلك \(Fmt.amount(state.confirmedAmount)) د.ل لهذه الحالة. اكتب مبلغًا لا يقلّ عنها."
        }
        return x
    }
    private var problems: [String: String] { attempted ? allProblems : [:] }
    private var unchanged: Bool {
        draft.editBody(base: base) == initial.editBody(base: base)
            && (draft.newEvidence ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        Page(title: "تعديل الحالة", hideTabs: true) {
            CaseEditStatus(state: state) { withdrawFailed = false; askWithdraw = true }
                .padding(.bottom, 8)
            VStack(alignment: .leading, spacing: 32) {
                EditSection(title: "النوع", note: state.trackLocked ? "لم يعد نوع هذه الحالة يتغيّر. وصف الحاجة يتغيّر." : nil) {
                    TypeStep(draft: $draft, problems: problems, intro: false, lockTrack: state.trackLocked)
                }
                EditSection(title: "الحاجة", note: state.amountLocked && draft.track == .financial ? "اكتمل الجمع، فالمبلغ ثابت." : nil) {
                    NeedStep(draft: $draft, problems: problems, lockAmount: state.amountLocked)
                }
                EditSection(title: "أهل الحالة") { BeneficiaryStep(draft: $draft, problems: problems) }
                EditSection(title: "صلتك") { RelationshipStep(draft: $draft, problems: problems) }
            }
            .modifier(Shake(trigger: shake))
            if stale {
                VStack(alignment: .leading, spacing: 6) {
                    InlineAlert(text: "تغيّرت الحالة بعد أن فتحتها هنا.")
                    Button("افتح النص الحالي") { Task { await reload() } }.buttonStyle(InfaqButtonStyle(variant: .text))
                }
                .transition(.opacity)
            }
            if let error { InlineAlert(text: error).transition(.opacity) }
            VStack(spacing: 10) {
                Button(state.needsApproval ? "أرسل التعديل للجنة" : "احفظ التعديل") { Task { await submit() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: sending))
                    .disabled(unchanged || stale)
                    .accessibilityIdentifier("edit.submit")
                Text(unchanged ? "لم تغيّر شيئًا بعد." : "يبقى النص السابق في سجل الحالة عند اللجنة.")
                    .font(Typo.body(13)).foregroundStyle(Palette.faint).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .contentTransition(.opacity)
            }
            .padding(.top, 8)
        }
        .animation(Motion.spring, value: problems)
        .animation(Motion.spring, value: error)
        .animation(Motion.spring, value: stale)
        .animation(Motion.quick, value: unchanged)
        .sensoryFeedback(.error, trigger: shake)
        .onChange(of: draft) { _, v in CaseEditDraftStore.save(v, key) }
        .alert("تسحب التعديل؟", isPresented: $askWithdraw) {
            Button("نعم، اسحبه", role: .destructive) { Task { await withdraw() } }
            Button("رجوع", role: .cancel) {}
        } message: {
            Text(withdrawFailed ? "لا تنظر فيه اللجنة، وتبقى الحالة كما هي الآن.\nما قدرنا نسحبه — جرّب مرة ثانية."
                                : "لا تنظر فيه اللجنة، وتبقى الحالة كما هي الآن.")
        }
        .overlay { if withdrawing { Color.black.opacity(0.001).ignoresSafeArea() } }   // no taps while withdrawing
    }

    private func submit() async {
        UIApplication.shared.endEditing()
        attempted = true
        guard !sending, !unchanged else { return }
        guard allProblems.isEmpty else { shake += 1; return }
        sending = true; error = nil
        do {
            let new = try await app.services.cases.saveContent(caseId: state.caseId, draft, version: state.version)
            CaseEditDraftStore.clear(key)
            sending = false
            onSaved(new)
            return
        } catch let e as ServiceError {
            if e.code == "VERSION_CHANGED" { stale = true }
            else if e.offline { error = "لست متصلًا الآن. ما كتبته محفوظ على هذا الجهاز — احفظه حين يعود الاتصال." }
            else { error = Self.errors[e.code ?? ""] ?? Self.fallback }
        } catch {
            self.error = Self.fallback
        }
        sending = false
    }

    private func withdraw() async {
        withdrawing = true
        do {
            try await app.services.cases.withdrawEdit(caseId: state.caseId)
            CaseEditDraftStore.clear(key)
            withdrawing = false
            await reload()
        } catch {
            withdrawing = false
            withdrawFailed = true
            askWithdraw = true
        }
    }

    /// `zc` / `Bc`
    static let fallback = "ما قدرنا نحفظ التعديل — جرّب مرة ثانية. ما كتبته محفوظ على هذا الجهاز."
    static let errors: [String: String] = [
        "TRACK_LOCKED": "لم يعد نوع هذه الحالة يتغيّر. أعده كما كان، ثم أرسل التعديل.",
        "AMOUNT_LOCKED": "اكتمل الجمع، فلم يعد المبلغ يتغيّر.",
        "AMOUNT_BELOW_CONFIRMED": "وصلك أكثر من هذا المبلغ. اكتب مبلغًا لا يقلّ عمّا أكّدته.",
        "DATE_PASSED": "الموعد الحرج مضى — اختر موعدًا قادمًا.",
        "CASE_REJECTED": "لم تقبل اللجنة هذه الحالة، فلا تُعدَّل.",
    ]
}

/// `Vc`: a titled section of the edit form.
private struct EditSection<Content: View>: View {
    let title: String
    var note: String? = nil
    @ViewBuilder var content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Typo.display(20)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader)
                if let note { Text(note).font(Typo.body(14)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true) }
            }
            VStack(alignment: .leading, spacing: 20) { content() }
        }
    }
}

/// `Hc`: where the case's edits stand.
private struct CaseEditStatus: View {
    let state: CaseContent
    let onWithdraw: () -> Void
    var body: some View {
        if let p = state.pending {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: "تعديلك عند اللجنة، أرسلته \(Fmt.relative(p.proposedAt)). الحالة كما هي حتى توافق، وما تراه هنا هو نصّك المقترح: غيّره وأرسله من جديد إن شئت.")
                    .font(Typo.body(15)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                Button("اسحب التعديل", action: onWithdraw).buttonStyle(InfaqButtonStyle(variant: .text))
                    .accessibilityIdentifier("edit.withdraw")
            }
            .padding(.horizontal, 18).padding(.top, 16).padding(.bottom, 6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.panel))
        } else {
            VStack(alignment: .leading, spacing: 12) {
                if let d = state.lastDecision, d.status == .rejected {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("لم تعتمد اللجنة تعديلك السابق").font(Typo.body(16, .semibold)).foregroundStyle(Palette.clayInk)
                        if let r = d.reason { Text(r).font(Typo.body(15)).foregroundStyle(Palette.ink) }
                        Text(verbatim: "\(Fmt.relative(d.decidedAt)) · الحالة كما كانت").font(Typo.body(13)).foregroundStyle(Palette.faint)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.clayWash))
                }
                if let d = state.lastDecision, d.status == .approved {
                    HStack(spacing: 8) {
                        Icon("check", size: 16).foregroundStyle(Palette.accent)
                        Text(verbatim: "اعتمدت اللجنة تعديلك الأخير \(Fmt.relative(d.decidedAt)).").font(Typo.body(15)).foregroundStyle(Palette.ink)
                    }
                }
                Text(state.needsApproval ? "قيّمت اللجنة هذه الحالة، فيصلها تعديلك أولًا. تبقى الحالة كما هي، ويستمر الجمع، حتى توافق."
                                         : "لم تقيّم اللجنة هذه الحالة بعد، فيُحفظ تعديلك مباشرة وتقرؤه بنصّه الجديد.")
                    .font(Typo.body(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// `Gc`: after saving.
private struct CaseEditSaved: View {
    let pending: Bool
    let done: () -> Void
    @State private var arrived = false
    var body: some View {
        VStack(spacing: 16) {
            Icon("check", size: 26).foregroundStyle(Palette.accent)
                .frame(width: 64, height: 64).background(Circle().fill(Palette.panel)).riseIn(0)
            Text(pending ? "وصل تعديلك إلى اللجنة" : "حُفظ التعديل").font(Typo.display(26)).foregroundStyle(Palette.emph)
                .multilineTextAlignment(.center).accessibilityAddTraits(.isHeader).riseIn(1)
            Text(pending ? "تبقى الحالة كما هي حتى يوافق أحد أعضائها، ونخبرك بالقرار." : "الحالة الآن بنصّها الجديد.")
                .font(Typo.body(16)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).riseIn(2)
            Button("إلى الحالة", action: done).buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true))
                .accessibilityIdentifier("edit.toCase").padding(.top, 8).riseIn(3)
        }
        .frame(maxWidth: .infinity).padding(.top, 40)
        .sensoryFeedback(.success, trigger: arrived)
        .onAppear { arrived = true }
    }
}
