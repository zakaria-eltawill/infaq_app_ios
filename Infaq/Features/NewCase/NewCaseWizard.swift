import SwiftUI

/// `/cases/new/:step?` (`Wl`): five steps — النوع · الحاجة · أهل الحالة · صلتك · الأمانة.
/// Full-screen cover with its own navigation stack: each step is pushed, so back / swipe-back returns
/// to the previous step (the web keeps steps in history). The draft autosaves per user.
struct NewCaseWizard: View {
    @Environment(AppState.self) private var app
    @State private var model: NewCaseModel
    @State private var path: [Int] = []

    init(userId: String) { _model = State(initialValue: NewCaseModel(userId: userId)) }

    var body: some View {
        ZStack {
            if model.done {
                NewCaseSuccess { app.composingCase = false; app.tab = .me; app.paths[.me] = [.guarantor] }
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
            } else {
                NavigationStack(path: $path) {
                    NewCaseStep(model: model, step: 1, next: { path.append(2) })
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button { app.composingCase = false } label: { Icon("close", size: 17) }
                                    .accessibilityLabel("إغلاق")
                                    .disabled(model.sending)
                            }
                        }
                        .navigationDestination(for: Int.self) { step in
                            NewCaseStep(model: model, step: step, next: { path.append(step + 1) })
                                .toolbarRole(.editor)   // chevron-only back button on pushed steps
                                .navigationBarBackButtonHidden(model.sending)
                        }
                }
                .tint(Palette.accent)
            }
        }
        .animation(Motion.spring, value: model.done)
        .task { await model.loadSubmission(app.services.cases) }
    }
}

@Observable
final class NewCaseModel {
    let userId: String
    var draft: CaseDraft { didSet { if !done { CaseDraftStore.save(draft, userId) } } }
    /// Steps whose problems are showing (web: errors appear after «نستمر» on that step, then live).
    var attempted: Set<Int> = []
    var showDraftBanner: Bool
    var submission: SubmissionStatus?
    var sending = false
    var failure: String?
    var attempt = 0
    var done = false

    init(userId: String) {
        self.userId = userId
        let d = CaseDraftStore.load(userId)
        draft = d
        showDraftBanner = d.isStarted
    }

    var blocked: Bool { submission.map { !$0.canSubmit } ?? false }
    func problems(_ step: Int) -> [String: String] { attempted.contains(step) ? draft.problems(step) : [:] }

    func loadSubmission(_ s: CaseService) async { if let v = try? await s.submission() { submission = v } }

    func clearDraft() {
        CaseDraftStore.clear(userId); draft = CaseDraft(); attempted = []; showDraftBanner = false
    }

    @MainActor func submit(_ s: CaseService) async {
        guard !sending else { return }
        sending = true; failure = nil
        do {
            try await s.submitCase(draft)
            CaseDraftStore.clear(userId)
            done = true
        } catch let e as ServiceError {
            if e.status == 400 { await loadSubmission(s) }
            failure = e.offline ? "لست متصلًا الآن. كل ما كتبته محفوظ على هذا الجهاز — وقّع حين يعود الاتصال."
                                : "ما قدرنا نرسل الحالة — جرّب مرة ثانية. كل ما كتبته محفوظ على هذا الجهاز."
            attempt += 1
        } catch {
            failure = "ما قدرنا نرسل الحالة — جرّب مرة ثانية. كل ما كتبته محفوظ على هذا الجهاز."
            attempt += 1
        }
        sending = false
    }
}

/// One wizard step with the shared chrome: stepper, (step 1) draft banner, fields, «نستمر» footer.
struct NewCaseStep: View {
    @Environment(AppState.self) private var app
    @Bindable var model: NewCaseModel
    let step: Int
    var next: () -> Void
    @State private var shake = 0
    @State private var confirmClear = false
    private let total = CaseDraft.stepLabels.count

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                if model.blocked, let s = model.submission {
                    EmptyStateCard(heading: "بين يديك \(Plural.w(s.activeCases, Plural.caseForm)) الآن",
                                   message: "يضمن العضو \(Plural.w(s.limit, Plural.caseFormAcc)) على الأكثر في وقت واحد، ليعطي كل حالة حقّها. حين تكتمل واحدة، اطرح التالية.",
                                   actionTitle: "إلى ضماناتي") {
                        app.composingCase = false; app.tab = .me; app.paths[.me] = [.guarantor]
                    }
                } else {
                    StepBar(labels: CaseDraft.stepLabels, current: step, label: "خطوات طرح الحالة")
                    if step == 1 && model.showDraftBanner { draftBanner }
                    VStack(alignment: .leading, spacing: 20) { fields }
                        .modifier(Shake(trigger: shake))
                    if step < total { footer }
                }
            }
            .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 32)
            .background(Color.clear.contentShape(Rectangle()).onTapGesture { UIApplication.shared.endEditing() })
            .animation(Motion.spring, value: model.problems(step))
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg.ignoresSafeArea())
        .navigationTitle("طرح حالة")
        .navigationBarTitleDisplayMode(.inline)
        .modifier(PageNote(note: model.blocked ? nil : "\(step) من \(total)"))
        .sensoryFeedback(.error, trigger: shake)
        .alert("نبدأ من جديد؟", isPresented: $confirmClear) {
            Button("نعم، امسحها", role: .destructive) { withAnimation(Motion.spring) { model.clearDraft() } }
            Button("رجوع", role: .cancel) {}
        } message: {
            Text("تُمسح المسودّة من هذا الجهاز، ولا يمكن استرجاعها.")
        }
    }

    private var draftBanner: some View {
        HStack(spacing: 12) {
            Text("هذه مسودّتك من المرة الماضية.").font(Typo.body(15)).foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            Button("ابدأ من جديد") { confirmClear = true }.buttonStyle(InfaqButtonStyle(variant: .text))
        }
        .padding(.leading, 16).padding(.trailing, 8).padding(.vertical, 4)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.panel))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var footer: some View {
        VStack(spacing: 12) {
            Button("نستمر", action: proceed)
                .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true))
                .accessibilityIdentifier("newcase.next")
            Text("تُحفظ مسودّتك تلقائيًا على هذا الجهاز").font(Typo.body(13)).foregroundStyle(Palette.faint)
                .frame(maxWidth: .infinity)
        }
    }

    private func proceed() {
        UIApplication.shared.endEditing()
        guard model.draft.isValid(step) else {
            model.attempted.insert(step)
            shake += 1
            return
        }
        model.attempted.remove(step)
        next()
    }

    @ViewBuilder private var fields: some View {
        let p = model.problems(step)
        switch step {
        case 1: TypeStep(draft: $model.draft, problems: p)
        case 2: NeedStep(draft: $model.draft, problems: p)
        case 3: BeneficiaryStep(draft: $model.draft, problems: p)
        case 4: RelationshipStep(draft: $model.draft, problems: p)
        default: TrustStep(model: model)
        }
    }
}

// MARK: Steps (shared with the case editor later)

struct TypeStep: View {
    @Binding var draft: CaseDraft
    var problems: [String: String]
    var intro = true
    /// Case editor: once the committee evaluated the case only its own track is shown (`lockTrack`).
    var lockTrack = false
    static let tracks: [(Track, String, String, String)] = [
        (.financial, "حالة مالية", "مبلغ محدّد — علاج، دين، ترميم…", "method-cash"),
        (.inKind, "احتياجات عينية", "مواد وأغراض — مؤونة، أجهزة، أثاث…", "method-inkind"),
        (.network, "حالة شبكة", "تحتاج معارف لا مالًا — عمل، طبيب، مشورة…", "share"),
    ]
    var body: some View {
        if intro {
            Text("أنت الضامن — تحمل الأمانة من الطرح إلى التوثيق. ما نوع الحالة؟").font(Typo.body(16)).foregroundStyle(Palette.muted)
        }
        VStack(alignment: .leading, spacing: 10) {
            Text("نوع الحالة").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            ForEach(Self.tracks.filter { !lockTrack || $0.0 == draft.track }, id: \.0) { t in
                RadioCard(title: t.1, hint: t.2, icon: t.3, checked: draft.track == t.0) {
                    draft.track = t.0
                    if t.0 == .network { draft.urgent = false; draft.criticalDate = nil }
                }
            }
            FieldError(text: problems["track"])
        }
        .sensoryFeedback(.selection, trigger: draft.track)
        VStack(alignment: .leading, spacing: 10) {
            Text("أقرب وصف للحاجة").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            CategoryPicker(selection: $draft.category)
            FieldError(text: problems["category"])
        }
    }
}

struct NeedStep: View {
    @Binding var draft: CaseDraft
    var problems: [String: String]
    var lockAmount = false
    var body: some View {
        InfaqTextArea(label: "وصف الحاجة", text: $draft.summary, maxLength: 1000,
                      helper: "اكتب الحاجة لا الأشخاص — هذا الوصف يراه الأعضاء.", error: problems["summary"])
        if draft.track == .financial {
            InfaqField(label: "المبلغ المطلوب", text: Binding(get: { draft.amount }, set: { draft.amount = String(CaseDraft.normaliseNumber($0).prefix(11)) }),
                       error: problems["amount"], helper: "بالدينار الليبي، كما في تقدير التكلفة.", ltr: true, suffix: "د.ل", keyboard: .decimalPad)
                .disabled(lockAmount)
        }
        InfaqField(label: "كم فردًا تخدم هذه الحالة؟",
                   text: Binding(get: { draft.familySize }, set: { draft.familySize = String(CaseDraft.normaliseNumber($0).replacingOccurrences(of: ".", with: "").prefix(2)) }),
                   error: problems["familySize"], helper: "قد يظهر للأعضاء في عنوان الحالة، بلا أسماء.", ltr: true, keyboard: .numberPad)
        if draft.track != .network {
            ToggleCard(title: "فكّ رقبة؟", hint: "إنقاذ من ضائقة حرجة: دَين خانق، علاج لا يحتمل التأجيل، خطر داهم.", isOn: $draft.urgent, clay: true) {
                AyahFrame(ayah: .balad11to16)
                VStack(alignment: .leading, spacing: 8) {
                    OptionalDateField(label: "الموعد الحرج", date: $draft.criticalDate, placeholder: "إن كان له موعد")
                    FieldError(text: problems["criticalDate"])
                }
                Text("تُقاطع الطابور بموافقة اللجنة فقط، وتُفتح للجمع بجانب حالة التركيز.")
                    .font(Typo.body(14)).foregroundStyle(Palette.clayInk).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct BeneficiaryStep: View {
    @Binding var draft: CaseDraft
    var problems: [String: String]
    var body: some View {
        HStack(spacing: 10) {
            Icon("lock", size: 16)
            Text("هذه التفاصيل تراها اللجنة فقط — لا تظهر لأي عضو.")
        }
        .font(Typo.body(14, .medium)).foregroundStyle(Palette.clayInk)
        .padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.clayWash))
        .accessibilityElement(children: .combine)
        InfaqField(label: "الاسم الكامل", text: limited(\.fullName, 120), error: problems["fullName"], helper: "الاسم كما في الهوية.")
        InfaqField(label: "رقم الهاتف", text: limited(\.phone, 30), error: problems["phone"], ltr: true, keyboard: .phonePad)
        InfaqField(label: "الحي والمدينة", text: limited(\.address, 300), error: problems["address"])
        InfaqTextArea(label: "وضع أهل الحالة", text: $draft.situation, maxLength: 2000,
                      helper: "من يعيل، وما الدخل، وما الذي جُرّب قبل هذا.", error: problems["situation"])
        EvidenceEditor(draft: $draft, problem: problems["newEvidence"])
    }
    private func limited(_ kp: WritableKeyPath<CaseDraft, String>, _ n: Int) -> Binding<String> {
        Binding(get: { draft[keyPath: kp] }, set: { draft[keyPath: kp] = String($0.prefix(n)) })
    }
}

struct RelationshipStep: View {
    @Binding var draft: CaseDraft
    var problems: [String: String]
    var body: some View {
        InfaqField(label: "ما صلتك بأهل الحالة؟", text: Binding(get: { draft.relationship }, set: { draft.relationship = String($0.prefix(500)) }),
                   error: problems["relationship"], helper: "مثل: جيران قدامى، أعرفهم منذ 15 سنة. تقرؤه اللجنة فقط.")
        ToggleCard(title: "قريب من الدرجة الأولى؟", hint: "إن كانوا كذلك يُعلَن للجنة، وتُستبعد من تقييم هذه الحالة.", isOn: $draft.closeRelative)
        Text("إعلان تعارض المصالح ليس اتهامًا — هو حماية للأمانة ولك. اللجنة تُقدّر الصراحة.")
            .font(Typo.body(15)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }
}

/// Step 5 (`Vl`): the trust certificate, signed by a 2-second hold.
struct TrustStep: View {
    @Environment(AppState.self) private var app
    @Bindable var model: NewCaseModel
    var body: some View {
        VStack(spacing: 20) {
            Seal(size: 120, filled: 0).riseIn(0)
            VStack(spacing: 8) {
                Text("شهادة الأمانة").font(Typo.body(14)).foregroundStyle(Palette.faint)
                Text("أشهد أن ما ذكرتُ حقّ، وأني أحمل هذه الأمانة كاملة: أستلم، وأوصل، وأوثّق — والله على ما أقول شهيد.")
                    .font(Typo.display(26)).foregroundStyle(Palette.emph).multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .riseIn(1)
            AyahFrame(ayah: .nisa58).riseIn(2)
            if let f = model.failure { InlineAlert(text: f) }
            VStack(spacing: 8) {
                HoldToSign(locked: false, duration: .milliseconds(2000), texts: .trust) { Task { await model.submit(app.services.cases) } }
                    .id(model.attempt)
                Text("اضغط مطوّلًا — ثانيتان، لحظة متأنية").font(Typo.body(14)).foregroundStyle(Palette.faint)
            }
            .riseIn(3)
        }
        .frame(maxWidth: .infinity)
        .animation(Motion.spring, value: model.failure)
    }
}

/// Success (`Hl`), outside the steps.
struct NewCaseSuccess: View {
    var done: () -> Void
    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Seal(size: 160, filled: 0).riseIn(0)
            Text("وصلت الحالة إلى اللجنة").font(Typo.display(28)).foregroundStyle(Palette.emph).multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader).riseIn(1)
            Text("تُراجع بسرّية تامة، ونوافيك بالقرار. شكرًا لأنك حملت الأمانة.")
                .font(Typo.body(16)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).riseIn(2)
            Spacer()
            Button("العودة لضماناتي", action: done)
                .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true))
                .accessibilityIdentifier("newcase.done")
                .riseIn(3)
        }
        .padding(.horizontal, 24).padding(.bottom, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.bg.ignoresSafeArea())
        .sensoryFeedback(.success, trigger: arrived)
        .onAppear { arrived = true }
    }
    @State private var arrived = false
}
