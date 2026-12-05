import Foundation
import Observation

/// In-memory backend for development and UI tests. Case texts are SAMPLE data written for the mock,
/// not copy from the web app; every UI string lives in the views.
@Observable
final class MockBackend: AuthService, CaseService, ContributionService, CircleService, NotificationService, GuarantorService, CommitteeService, AdminService {
    static let shared = MockBackend()

    enum Scenario: String, CaseIterable, Identifiable {
        case active = "دائرة نشطة"      // focus case, queue, completed, ledger entries
        case empty = "دائرة جديدة"      // nothing yet (matches the live circle on 2026-12-04)
        var id: String { rawValue }
    }
    var scenario: Scenario = .active
    var role: Role = .member
    var latency: Duration = .milliseconds(450)
    var failNext = false
    var signedIn = false
    /// Gate states for the landing logic (`-profile incomplete` / `-profile charter`).
    var profileComplete = true
    var needsCharter = false
    private var registered: (username: String, fullNameAr: String)?

    private func wait() async throws {
        try await Task.sleep(for: latency)
        if failNext { failNext = false; throw ServiceError(status: 500) }
    }

    // MARK: Auth
    var user: User {
        User(id: "u1", username: registered?.username ?? "adam", fullNameAr: profileComplete ? (registered?.fullNameAr ?? "آدم عبدالله") : nil,
             roles: role == .member ? [.member] : [.member, role], profileComplete: profileComplete, needsCharterAcceptance: needsCharter,
             charterVersion: 1, charterMonth: "2026-12", charterAcceptedAt: needsCharter ? nil : Self.date(-2), createdAt: Self.date(-3))
    }

    // Invite / reset tokens understood by the mock:
    //   join:  any token (valid) · "expired" · "used" · "revoked" · "unknown" · "fail"
    //   reset: any token (valid) · "expired"
    //   usernames "adam" and "taken" are already taken.
    func invite(token: String) async throws -> Invite {
        try await wait()
        switch token {
        case "expired": throw InviteRejection(state: .expired, inviterName: "سامي الورفلي")
        case "used": throw InviteRejection(state: .used, inviterName: "سامي الورفلي")
        case "revoked": throw InviteRejection(state: .revoked, inviterName: "سامي الورفلي")
        case "unknown": throw InviteRejection(state: .unknown)
        case "fail": throw ServiceError(status: 500)
        default: return Invite(inviterName: "سامي الورفلي", charterVersion: 1, charterMonth: "2026-12", expiresAt: Self.date(6))
        }
    }
    func usernameAvailable(token: String, username: String) async -> Bool? {
        try? await Task.sleep(for: .milliseconds(200))
        return !["adam", "taken"].contains(username.lowercased())
    }
    func register(token: String, _ r: Registration, charterVersion: Int) async throws -> User {
        try await wait()
        if ["adam", "taken"].contains(r.username.lowercased()) { throw ServiceError(status: 409) }
        if ["expired", "used"].contains(token) { throw ServiceError(status: 401) }
        registered = (r.username, r.fullNameAr)
        profileComplete = true; needsCharter = false; signedIn = true
        return user
    }
    func resetInfo(token: String) async throws -> ResetInfo {
        try await wait()
        guard token != "expired" else { throw ServiceError(status: 410) }
        return ResetInfo(name: "آدم عبدالله", username: "adam")
    }
    func resetPassword(token: String, password: String) async throws {
        try await wait()
        signedIn = false
    }
    func updateProfile(fullNameAr: String, phone: String, address: String) async throws -> User {
        try await wait()
        registered = (registered?.username ?? "adam", fullNameAr)
        profileComplete = true
        return user
    }
    func acceptCharter(version: Int) async throws -> User {
        try await wait()
        needsCharter = false
        return user
    }
    func restoreSession() async throws -> User? { try await Task.sleep(for: .milliseconds(900)); return signedIn ? user : nil }
    func login(username: String, password: String) async throws -> User {
        try await wait()
        guard !username.isEmpty, !password.isEmpty else { throw ServiceError(status: 401) }
        signedIn = true
        return user
    }
    func logout() async { signedIn = false }

    // MARK: Cases
    private var all: [CaseItem] {
        guard scenario == .active else { return [] }
        let promoted = [Self.review2, Self.review1].compactMap { overrides[$0.id] }.filter { ![.submitted, .underReview, .rejected].contains($0.status) }
        return [Self.focusCase, Self.queue1, Self.queue2, Self.network1, Self.network2, Self.closed1, Self.closed2, Self.delivering1].map { overrides[$0.id] ?? $0 } + promoted
    }
    /// Cases only the committee (and their guarantor) can see.
    private var reviewCases: [CaseItem] {
        guard scenario == .active else { return [] }
        return [Self.review2, Self.review1].map { overrides[$0.id] ?? $0 }.filter { [.submitted, .underReview, .rejected].contains($0.status) }
    }
    /// In-memory writes (mock only — nothing leaves the device).
    private var overrides: [String: CaseItem] = [:]
    private var scored: [String: Date] = [:]
    private var delivery: [String: (String, Date, String?)] = [:]
    private var pendingStories: [String: (String, Date)] = [MockBackend.closed2.id: (MockBackend.closed2Notes, MockBackend.date(-2))]
    private var offered: Set<String> = []
    /// Cases submitted from the wizard (mock only).
    private(set) var submittedCases: [CaseDraft] = []
    var caseLimit = 2
    func submission() async throws -> SubmissionStatus {
        try await wait()
        let active = 1 + submittedCases.count
        return SubmissionStatus(canSubmit: active < caseLimit, activeCases: active, limit: caseLimit)
    }
    func submitCase(_ d: CaseDraft) async throws {
        try await wait()
        guard 1 + submittedCases.count < caseLimit else { throw ServiceError(status: 400) }
        submittedCases.append(d)
    }
    func offer(caseId: String, text: String) async throws {
        try await wait()
        offered.insert(caseId)
    }
    // MARK: Case edit (sample beneficiary details are mock data)
    private var edits: [String: CaseContent] = [:]
    private func baseContent(_ c: CaseItem) -> CaseContent {
        var d = CaseDraft()
        d.track = c.track; d.category = c.category; d.summary = c.summary
        d.amount = c.targetAmount.map { String(Int($0)) } ?? ""
        d.familySize = c.familySize.map(String.init) ?? ""
        d.urgent = c.isEmergency; d.criticalDate = c.criticalDate
        d.fullName = "محمود سالم الزوي"; d.phone = "0912345678"; d.address = "حي الأندلس، طرابلس"
        d.situation = "يعيش مع والدته، ولا دخل ثابتًا للأسرة منذ تخرّجه."
        d.evidence = ["صورة من شهادة التخرّج"]
        d.relationship = "جيران منذ عشر سنوات."
        let evaluated = ![.submitted, .underReview].contains(c.status)
        return CaseContent(caseId: c.id, version: 1, canEdit: c.status != .rejected, trackLocked: evaluated,
                           amountLocked: c.targetAmount.map { c.confirmedAmount >= $0 } ?? false,
                           needsApproval: evaluated, confirmedAmount: c.confirmedAmount, content: d)
    }
    func content(caseId: String) async throws -> CaseContent {
        try await wait()
        guard let c = (all + reviewCases).first(where: { $0.id == caseId }), c.guarantorUsername == user.username else { throw ServiceError(status: 404) }
        return edits[caseId] ?? baseContent(c)
    }
    func saveContent(caseId: String, _ d: CaseDraft, version: Int) async throws -> CaseContent {
        var s = try await content(caseId: caseId)
        guard version == s.version else { throw ServiceError(status: 409, code: "VERSION_CHANGED") }
        if s.trackLocked && d.track != s.content.track { throw ServiceError(status: 400, code: "TRACK_LOCKED") }
        var clean = d; clean.newEvidence = nil
        let name = user.fullNameAr ?? user.username
        let title = all.first { $0.id == caseId }?.title ?? ""
        caseChanges.removeAll { $0.caseId == caseId && $0.status == .pending }
        if s.needsApproval {
            s.pending = PendingEdit(id: "e\(s.version)", proposedAt: .now, content: clean)
            caseChanges.insert(CaseChange(id: "ch-\(caseId)-\(s.version)", caseId: caseId, caseTitle: title, status: .pending,
                changedFields: CaseChange.diff(s.content, clean), before: s.content, after: clean, proposedByName: name,
                proposedAt: .now, viewerCanDecide: false), at: 0)
        } else {
            caseChanges.insert(CaseChange(id: "ch-\(caseId)-\(s.version)", caseId: caseId, caseTitle: title, status: .applied,
                changedFields: CaseChange.diff(s.content, clean), before: s.content, after: clean, proposedByName: name,
                proposedAt: .now, viewerCanDecide: false), at: 0)
            s.content = clean; s.lastDecision = nil
        }
        s.version += 1
        edits[caseId] = s
        return s
    }
    func withdrawEdit(caseId: String) async throws {
        var s = try await content(caseId: caseId)
        s.pending = nil
        edits[caseId] = s
        if let i = caseChanges.firstIndex(where: { $0.caseId == caseId && $0.status == .pending }) { caseChanges[i].status = .withdrawn }
    }
    func hasPendingEdit(_ caseId: String) -> Bool { edits[caseId]?.pending != nil }

    func focus() async throws -> CaseItem? { try await wait(); return all.first { $0.status == .focus } }
    func cases() async throws -> [CaseItem] { try await wait(); return all }
    func caseDetail(id: String) async throws -> CaseItem {
        try await wait()
        guard let c = (all + reviewCases).first(where: { $0.id == id }) else { throw ServiceError(status: 404) }
        return c
    }
    func board() async throws -> Board {
        try await wait()
        let a = all
        return Board(focus: a.filter { $0.status == .focus }, emergencyReviews: [],
                     waiting: a.filter { $0.status == .approved && $0.track != .network },
                     network: a.filter { $0.track == .network && $0.status == .approved }.map { var c = $0; c.viewerOffered = offered.contains(c.id); return c },
                     completed: a.filter { $0.status == .closed })
    }

    // MARK: Contributions
    func mine() async throws -> [MyContribution] {
        try await wait()
        guard scenario == .active else { return [] }
        return [MyContribution(id: "k1", caseId: Self.focusCase.id, caseSummary: Self.focusCase.summary, method: .bank, amount: 250,
                               confirmedAmount: nil, isConfirmed: false, confirmer: .guarantor, createdAt: Self.date(-1), referenceCode: "INF-4K7Q")]
    }

    func contribute(caseId: String, method: ContributionMethod, amount: Double?, items: [String]) async throws -> ContributionReceipt {
        try await wait()
        let ref = "INF-" + String((0..<4).map { _ in "ABCDEFGHJKMNPQRSTUVWXYZ23456789".randomElement()! })
        let own = all.first { $0.id == caseId }?.guarantorUsername == user.username
        return ContributionReceipt(method: method, amount: amount, items: items, referenceCode: method == .inKind ? nil : ref, confirmer: own ? .committee : .guarantor)
    }

    // MARK: Circle & ledger
    func circle() async throws -> CircleInfo {
        try await wait()
        return scenario == .active ? CircleInfo(membersCount: 18, gaveThisMonth: 7, month: "2026-12", daysLeft: 26)
                                   : CircleInfo(membersCount: 4, gaveThisMonth: 0, month: "2026-12", daysLeft: 26)
    }
    func cycles() async throws -> [String] { try await wait(); return scenario == .active ? ["2026-12", "2026-11"] : ["2026-12"] }
    func ledger(month: String) async throws -> Ledger {
        try await wait()
        guard scenario == .active else { return Ledger(month: month, isOpen: true, confirmedTotal: 0, disbursedTotal: 0, rolledOverTotal: 0, entries: [], matched: 0, mismatched: 0) }
        let e: [LedgerEntry] = [
            .init(id: "l1", kind: .contribution, method: .bank, date: Self.date(-1), caseSummary: Self.focusCase.summary, state: .awaitingGuarantor),
            .init(id: "l2", kind: .contribution, method: .cash, date: Self.date(-2), caseSummary: Self.focusCase.summary, state: .confirmed),
            .init(id: "l3", kind: .contribution, method: .inKind, date: Self.date(-3), caseSummary: Self.focusCase.summary, state: .confirmed),
            .init(id: "l4", kind: .disbursement, method: nil, date: Self.date(-4), caseSummary: Self.closed1.summary, state: .documented),
        ]
        return Ledger(month: month, isOpen: month == "2026-12", confirmedTotal: 3850, disbursedTotal: 5000, rolledOverTotal: 0, entries: e, matched: 3, mismatched: 0)
    }

    // MARK: Notifications
    func list() async throws -> [AppNotification] {
        try await wait()
        guard scenario == .active else { return [] }
        return [AppNotification(id: "n1", title: "حالة تركيز جديدة", body: "نُشرت حالة التركيز لهذه الدورة.", path: "/home", readAt: nil, createdAt: Self.date(0)),
                AppNotification(id: "n2", title: "أُكّدت مساهمتك", body: "أكّد الضامن استلام مساهمتك.", path: "/me#contributions", readAt: Self.date(-1), createdAt: Self.date(-2))]
    }
    func unreadCount() async throws -> Int { scenario == .active ? 1 : 0 }

    // MARK: Sample data
    static func date(_ days: Int) -> Date { Calendar.current.date(byAdding: .day, value: days, to: .now)! }
    static let focusCase = CaseItem(id: "c-focus", status: .focus, track: .financial, category: .medical,
        summary: "عملية جراحية لأمٍّ تعيل ثلاثة أطفال، والتأمين لا يغطي إلا جزءًا من تكلفتها. المبلغ المطلوب هو الفرق الذي بقي بعد ما جمعته العائلة بنفسها.",
        familySize: 4, targetAmount: 8000, confirmedAmount: 3850, guarantorUsername: "sami", guarantorFullName: "سامي الورفلي", guarantorPhone: "+218910000000",
        monthsActive: 2, contributorsCount: 7, membersCount: 18)
    static let queue1 = CaseItem(id: "c-q1", status: .approved, track: .financial, category: .debt, summary: "دين إيجار متراكم يهدد بإخلاء أسرة من بيتها.",
        familySize: 5, targetAmount: 4500, guarantorUsername: "huda", guarantorFullName: "هدى بن علي", queuePosition: 1, effectiveScore: 4.2, createdAt: date(-12))
    static let queue2 = CaseItem(id: "c-q2", status: .approved, track: .inKind, category: .poorFamily, summary: "مؤونة شهرين وملابس شتوية لأسرة نازحة.",
        familySize: 6, guarantorUsername: "omar", guarantorFullName: "عمر الفيتوري", queuePosition: 2, effectiveScore: 3.6, createdAt: date(-20))
    static let network2 = CaseItem(id: "c-n2", status: .approved, track: .network, category: .medical,
        summary: "طفل في السابعة يحتاج متابعة عند طبيب أعصاب أطفال، والعائلة لا تعرف من تسأل.",
        familySize: 4, guarantorUsername: "sami", guarantorFullName: "سامي الورفلي", createdAt: date(-4))
    static let network1 = CaseItem(id: "c-n1", status: .approved, track: .network, category: .jobSeeking, summary: "شاب أنهى دراسة المحاسبة ويبحث عن عمل في طرابلس.",
        familySize: 1, guarantorUsername: "adam", guarantorFullName: "آدم عبدالله", createdAt: date(-9))
    static let closed1 = CaseItem(id: "c-done", status: .closed, track: .financial, category: .medical, summary: "علاج طبيعي لطفل بعد كسر في الساق.",
        familySize: 3, targetAmount: 5000, confirmedAmount: 5000, guarantorUsername: "huda", guarantorFullName: "هدى بن علي",
        monthsActive: 1, contributorsCount: 11, membersCount: 18, deliveryReferenceCode: "DLV-82QX",
        outcomeStory: "أنهى الطفل جلسات العلاج، وعاد يمشي إلى مدرسته بنفسه.", createdAt: date(-60), closedAt: date(-15))
    static let closed2 = CaseItem(id: "c-done2", status: .closed, track: .inKind, category: .poorFamily, summary: "أثاث وأجهزة أساسية لأسرة انتقلت إلى بيت جديد.",
        familySize: 6, guarantorUsername: "omar", guarantorFullName: "عمر الفيتوري",
        monthsActive: 1, contributorsCount: 8, membersCount: 18, deliveryReferenceCode: "DLV-4K7M", createdAt: date(-50), closedAt: date(-2))
    static let closed2Notes = "استقرّت الأسرة في البيت الجديد، وصار للأطفال مكان للنوم والمذاكرة. اشترينا الثلاجة من محل أبو بكر في سوق الجمعة، والأم تقول إنها أول مرة منذ سنتين تطبخ لأسبوع كامل."
    static let closed1Notes = "أنهى الطفل جلسات العلاج الطبيعي في مركز الشفاء، وعاد يمشي إلى مدرسته بنفسه."
    /// Sample edits for the committee (mock data).
    static let seedChanges: [CaseChange] = {
        var before = CaseDraft(); before.track = .financial; before.category = .debt; before.summary = queue1.summary
        before.amount = "4500"; before.familySize = "5"; before.fullName = "خديجة ر."; before.phone = "0923456789"
        before.address = "حي الزهور، طرابلس"; before.situation = "أرملة تعيل أربعة أبناء، وتراكم الإيجار ستة أشهر."; before.evidence = ["عقد الإيجار"]
        before.relationship = "جارتي منذ سنوات."
        var after = before
        after.summary = "دين إيجار متراكم لستة أشهر يهدد بإخلاء أسرة من بيتها قبل نهاية الشهر."
        after.amount = "5200"; after.evidence = ["عقد الإيجار", "إنذار الإخلاء من المالك"]
        var older = before; older.summary = "دين إيجار يهدد أسرة بالإخلاء."
        return [
            CaseChange(id: "ch-q1-2", caseId: queue1.id, caseTitle: queue1.title, status: .pending, changedFields: CaseChange.diff(before, after),
                       before: before, after: after, proposedByName: "هدى بن علي", proposedAt: date(-1), viewerCanDecide: true),
            CaseChange(id: "ch-q1-1", caseId: queue1.id, caseTitle: queue1.title, status: .approved, changedFields: CaseChange.diff(older, before),
                       before: older, after: before, proposedByName: "هدى بن علي", proposedAt: date(-9),
                       decidedByName: "سامي الورفلي", decidedAt: date(-8), viewerCanDecide: false),
        ]
    }()
    static let delivering1 = CaseItem(id: "c-g1", status: .delivering, track: .financial, category: .poorFamily,
        summary: "إيجار ثلاثة أشهر وفواتير كهرباء متأخرة لأسرة فقدت معيلها.",
        familySize: 5, targetAmount: 3000, confirmedAmount: 3000, guarantorUsername: "adam", guarantorFullName: "آدم عبدالله",
        monthsActive: 1, contributorsCount: 9, membersCount: 18, deliveryDueAt: date(9), createdAt: date(-40))
    static let review1 = CaseItem(id: "c-r1", status: .underReview, track: .financial, category: .medical,
        summary: "أب يحتاج جلسات غسيل كلى أسبوعية في مصحة خاصة بعد توقف الجهاز في المستشفى العام القريب من بيته.",
        familySize: 4, targetAmount: 6000, guarantorUsername: "huda", guarantorFullName: "هدى بن علي", createdAt: date(-3))
    static let review2 = CaseItem(id: "c-r2", status: .submitted, track: .financial, category: .debt,
        summary: "دين مستحق خلال أسبوعين، وصاحبه مهدد بالحبس إن لم يُسدَّد.",
        familySize: 3, targetAmount: 2500, guarantorUsername: "omar", guarantorFullName: "عمر الفيتوري", emergencyRequested: true, createdAt: date(-1))

    // MARK: Guarantor (sample names are mock data)
    private var confirmed: [String: Double?] = [:]
    private var guarantorRows: [GuarantorContribution] {
        let names = ["سالم", "مريم", "خالد", "فاطمة", "يوسف"]
        let amounts: [Double?] = [500, 750, nil, 1000, 750]
        return names.indices.map { i in
            GuarantorContribution(id: "g\(i)", caseId: Self.delivering1.id, caseTitle: Self.delivering1.title, name: names[i],
                method: amounts[i] == nil ? .inKind : (i % 2 == 0 ? .bank : .cash), amount: amounts[i], confirmedAmount: amounts[i],
                items: amounts[i] == nil ? ["بطانيات", "مدفأة"] : [], status: .confirmed, viewerCanConfirm: true, confirmer: .guarantor,
                createdAt: Self.date(-20 + i * 2), referenceCode: i % 2 == 0 ? "INF-\(4200 + i)" : nil)
        }
    }
    func guarantees() async throws -> [Guarantee] {
        try await wait()
        let mine = all.filter { $0.guarantorUsername == user.username }
        return mine.map { c in
            Guarantee(c: c,
                      contributions: c.id == Self.delivering1.id ? guarantorRows : [],
                      offers: c.id == Self.network1.id ? [
                        Offer(id: "o1", name: "نادية الترهوني", phone: "+218920000001",
                              text: "مكتبنا يبحث عن محاسب مبتدئ. يرسل سيرته وأرتّب له مقابلة الأسبوع القادم.", createdAt: Self.date(-1)),
                        Offer(id: "o2", name: "إبراهيم", phone: nil, text: "أعرف شركة توظّف خريجين جددًا، أقدر أعرّفه على مديرها.", createdAt: Self.date(-4)),
                      ] : [])
        }
    }
    func bankAccount() async throws -> BankAccountInfo {
        try await wait()
        return BankAccountInfo(details: bank, banks: Self.banks)
    }
    /// Sample bank list (the live list comes from the API).
    static let banks = ["مصرف الجمهورية", "مصرف الوحدة", "مصرف التجارة والتنمية", "مصرف شمال أفريقيا", "المصرف التجاري الوطني", "مصرف الصحارى"]
    private var bank: BankAccount? = BankAccount(bankName: "مصرف الجمهورية", holderName: "آدم عبدالله", accountNumber: "0012345678901", iban: nil)
    func saveBankAccount(_ a: BankAccount) async throws {
        try await wait()
        if let iban = a.iban, !Self.ibanChecks(iban) { throw ServiceError(status: 400) }
        bank = a
    }
    /// ISO 13616 mod-97 check (the server's IBAN validation).
    static func ibanChecks(_ iban: String) -> Bool {
        let s = Array(iban.dropFirst(4) + iban.prefix(4))
        var rem = 0
        for ch in s {
            guard let v = ch.isNumber ? ch.wholeNumberValue : (ch.asciiValue.map { Int($0) - 55 }) else { return false }
            for d in String(v) { rem = (rem * 10 + d.wholeNumberValue!) % 97 }
        }
        return rem == 1
    }
    func confirm(contributionId: String, amount: Double?) async throws {
        try await wait()
        confirmed[contributionId] = amount
    }

    // MARK: Committee
    private var ownGift: GuarantorContribution {
        GuarantorContribution(id: "cg1", caseId: Self.focusCase.id, caseTitle: Self.focusCase.title, name: "سامي الورفلي", method: .cash,
            amount: 300, items: [], status: confirmed.keys.contains("cg1") ? .confirmed : .recorded, viewerCanConfirm: true,
            confirmer: .committee, createdAt: Self.date(-1), referenceCode: nil)
    }
    func committeeBoard() async throws -> CommitteeBoard {
        try await wait()
        guard scenario == .active else { return CommitteeBoard(pending: [], changes: [], ownGifts: [], stories: [], followUps: []) }
        let d = overrides[Self.delivering1.id] ?? Self.delivering1
        let a = all
        let stories = pendingStories.compactMap { id, v in a.first { $0.id == id }.map { StoryReview(c: $0, guarantorName: $0.guarantorName, filedAt: v.1) } }
            .sorted { $0.filedAt > $1.filedAt }
        return CommitteeBoard(pending: reviewCases.filter { [.submitted, .underReview].contains($0.status) },
                              changes: caseChanges.filter { $0.status == .pending }, ownGifts: [ownGift], stories: stories,
                              followUps: d.status == .delivering ? [FollowUp(c: d, daysSinceFunded: 5, isOverdue: false)] : [])
    }
    func committeeCase(id: String) async throws -> CommitteeCase {
        try await wait()
        guard let c = (reviewCases + all).first(where: { $0.id == id }) else { throw ServiceError(status: 404) }
        let d = delivery[id]
        switch id {
        case Self.review1.id:
            return CommitteeCase(c: c, beneficiaryName: "عبد السلام م.", address: "حي الأندلس، طرابلس",
                situation: "يعيل أسرته من راتب تقاعدي لا يكفي، وتوقف جهاز الغسيل في المستشفى العام منذ شهرين. جرّبت الأسرة الاقتراض من الأقارب.",
                evidence: ["تقرير طبي من المستشفى", "فاتورة تقديرية من المصحة"], relation: "جار قديم، أعرفه منذ عشر سنوات.",
                scoredAt: scored[id], viewerIsGuarantor: c.guarantorUsername == user.username)
        case Self.review2.id:
            return CommitteeCase(c: c, beneficiaryName: "ميلود ع.", address: "سوق الجمعة، طرابلس",
                situation: "دين تجاري بعد إغلاق محله، وموعد السداد بعد أسبوعين.", evidence: ["صورة سند الدين"],
                relation: "زميل عمل سابق.", emergencyRequested: true, scoredAt: scored[id], viewerIsGuarantor: false)
        default:
            return CommitteeCase(c: c, beneficiaryName: nil, address: nil, situation: nil, relation: nil,
                                 scoredAt: scored[id] ?? (c.effectiveScore != nil ? Self.date(-10) : nil),
                                 deliveryNotes: d?.0, deliveredOn: d?.1, receiptNumber: d?.2, viewerIsGuarantor: c.guarantorUsername == user.username)
        }
    }
    func score(caseId: String, axes: ScoreAxes) async throws {
        try await wait()
        scored[caseId] = .now
        if var c = (reviewCases + all).first(where: { $0.id == caseId }) {
            c.effectiveScore = axes.average
            if c.status == .submitted { c.status = .underReview }
            overrides[caseId] = c
        }
    }
    func decide(caseId: String, approve: Bool, reason: String) async throws {
        try await wait()
        guard var c = (reviewCases + all).first(where: { $0.id == caseId }) else { throw ServiceError(status: 404) }
        c.status = approve ? .approved : .rejected
        if approve { c.queuePosition = 3 }
        overrides[caseId] = c
    }

    // MARK: Committee — emergencies, focus, edits, stories
    private var emergencies: [String: EmergencyInfo] = [
        MockBackend.review2.id: EmergencyInfo(isEmergency: true, promoted: false, approvalsCount: 1, approvalsNeeded: 2, approvedByUsernames: ["sami"]),
    ]
    private func caseFor(_ id: String) throws -> CaseItem {
        guard let c = (reviewCases + all).first(where: { $0.id == id }) else { throw ServiceError(status: 404) }
        return c
    }
    func emergency(caseId: String) async throws -> EmergencyInfo? {
        let c = try caseFor(caseId)
        return emergencies[caseId] ?? EmergencyInfo(isEmergency: c.isEmergency, promoted: c.isEmergency, approvalsCount: 0, approvalsNeeded: 2, approvedByUsernames: [])
    }
    func flagEmergency(caseId: String, reason: String) async throws -> EmergencyInfo {
        try await wait()
        _ = try caseFor(caseId)
        let e = EmergencyInfo(isEmergency: true, promoted: false, approvalsCount: 1, approvalsNeeded: 2, approvedByUsernames: [user.username])
        emergencies[caseId] = e
        return e
    }
    func approveEmergency(caseId: String) async throws -> EmergencyInfo {
        try await wait()
        var c = try caseFor(caseId)
        guard var e = emergencies[caseId], !e.approvedByUsernames.contains(user.username) else { throw ServiceError(status: 400) }
        e.approvedByUsernames.append(user.username); e.approvalsCount += 1
        if e.approvalsCount >= e.approvalsNeeded { e.promoted = true; c.isEmergency = true; overrides[caseId] = c }
        emergencies[caseId] = e
        return e
    }
    func demoteFocus(caseId: String) async throws {
        try await wait()
        guard var c = all.first(where: { $0.id == caseId }), c.status == .focus, c.confirmedAmount == 0 else { throw ServiceError(status: 400) }
        c.status = .approved; overrides[caseId] = c
    }
    func publishFocus(caseId: String) async throws {
        try await wait()
        guard all.first(where: { $0.status == .focus }) == nil else { throw ServiceError(status: 400) }
        var c = try caseFor(caseId)
        guard c.status == .approved else { throw ServiceError(status: 400) }
        c.status = .focus; c.queuePosition = nil; c.monthsActive = 1; overrides[caseId] = c
    }
    func moveToDelivery(caseId: String) async throws {
        try await wait()
        var c = try caseFor(caseId)
        guard c.status == .focus else { throw ServiceError(status: 400) }
        c.status = .delivering; c.deliveryDueAt = Self.date(14); overrides[caseId] = c
    }
    private var caseChanges: [CaseChange] = MockBackend.seedChanges
    func changes(caseId: String) async throws -> [CaseChange] {
        try await wait()
        let c = try caseFor(caseId)
        return caseChanges.filter { $0.caseId == caseId }.map { var x = $0; x.caseTitle = c.title; return x }
    }
    func approveChange(id: String) async throws {
        try await wait()
        guard let i = caseChanges.firstIndex(where: { $0.id == id }), caseChanges[i].status == .pending else { throw ServiceError(status: 409) }
        caseChanges[i].status = .approved; caseChanges[i].decidedByName = user.fullNameAr ?? user.username; caseChanges[i].decidedAt = .now
        let a = caseChanges[i].after
        if var c = (reviewCases + all).first(where: { $0.id == caseChanges[i].caseId }) {
            c.summary = a.summary; if let cat = a.category { c.category = cat }
            if let v = CaseDraft.parseAmount(a.amount) { c.targetAmount = v }
            c.familySize = Int(a.familySize)
            overrides[c.id] = c
        }
    }
    func rejectChange(id: String, reason: String) async throws {
        try await wait()
        guard let i = caseChanges.firstIndex(where: { $0.id == id }), caseChanges[i].status == .pending else { throw ServiceError(status: 409) }
        caseChanges[i].status = .rejected; caseChanges[i].reason = reason
        caseChanges[i].decidedByName = user.fullNameAr ?? user.username; caseChanges[i].decidedAt = .now
    }
    private var publishedStories: [String: String] = [:]
    func story(caseId: String) async throws -> OutcomeStory {
        try await wait()
        guard let c = all.first(where: { $0.id == caseId }), c.status == .closed else { throw ServiceError(status: 404) }
        let pending = pendingStories[caseId]
        let notes = pending?.0 ?? Self.closed1Notes
        return OutcomeStory(c: c, notes: notes, guarantorName: c.guarantorName, filedAt: pending?.1 ?? c.closedAt ?? .now,
                            publishedStory: publishedStories[caseId] ?? c.outcomeStory, viewerCanPublish: c.guarantorUsername != user.username)
    }
    func publishStory(caseId: String, text: String) async throws {
        try await wait()
        guard var c = all.first(where: { $0.id == caseId }) else { throw ServiceError(status: 404) }
        guard c.guarantorUsername != user.username else { throw ServiceError(status: 403) }
        c.outcomeStory = text; overrides[caseId] = c
        publishedStories[caseId] = text
        pendingStories[caseId] = nil
    }

    // MARK: Guarantor reports
    func submitDelivery(caseId: String, notes: String, deliveredOn: Date, receiptNumber: String?) async throws {
        try await wait()
        guard var c = all.first(where: { $0.id == caseId }) else { throw ServiceError(status: 404) }
        guard c.status == .delivering || (c.track == .network && c.status == .approved) else { throw ServiceError(status: 400) }
        delivery[caseId] = (notes, deliveredOn, receiptNumber)
        c.status = .resolved
        c.deliveryReferenceCode = "DLV-" + String(UUID().uuidString.prefix(4))
        overrides[caseId] = c
    }
    func submitOutcome(caseId: String, story: String) async throws {
        try await wait()
        guard var c = all.first(where: { $0.id == caseId }), c.status == .resolved else { throw ServiceError(status: 400) }
        c.status = .closed
        c.outcomeStory = nil          // published only after committee review («تراجعه اللجنة قبل نشره في الأرشيف.»)
        pendingStories[caseId] = (story, .now)
        c.closedAt = .now
        overrides[caseId] = c
    }

    // MARK: Admin (sample members are mock data)
    private var adminInvites: [AdminInvite] = [
        AdminInvite(id: "i1", state: .active, createdAt: MockBackend.date(-2), expiresAt: MockBackend.date(5)),
        AdminInvite(id: "i2", state: .used, createdAt: MockBackend.date(-12), expiresAt: MockBackend.date(-5), usedByName: "نادية الترهوني"),
        AdminInvite(id: "i3", state: .expired, createdAt: MockBackend.date(-30), expiresAt: MockBackend.date(-23)),
    ]
    private var others: [Member] = [
        Member(id: "u2", username: "sami", fullNameAr: "سامي الورفلي", roles: [.member, .committee], status: .active, phone: "+218910000000",
               address: "حي الأندلس، طرابلس", createdAt: MockBackend.date(-90), profileComplete: true, charterAcceptedAt: MockBackend.date(-89)),
        Member(id: "u3", username: "huda", fullNameAr: "هدى بن علي", roles: [.member, .committee], status: .active, phone: "+218920000002",
               address: "قرقارش، طرابلس", createdAt: MockBackend.date(-88), profileComplete: true, charterAcceptedAt: MockBackend.date(-88)),
        Member(id: "u4", username: "omar", fullNameAr: "عمر الفيتوري", roles: [.member, .committee], status: .active, phone: "+218910000004",
               address: "سوق الجمعة، طرابلس", createdAt: MockBackend.date(-80), profileComplete: true, charterAcceptedAt: MockBackend.date(-79)),
        Member(id: "u5", username: "nadia", fullNameAr: "نادية الترهوني", roles: [.member], status: .active, phone: "+218920000001",
               address: "بن عاشور، طرابلس", createdAt: MockBackend.date(-10), profileComplete: true, charterAcceptedAt: nil),
        Member(id: "u6", username: "ibrahim", fullNameAr: nil, roles: [.member], status: .active, phone: nil, address: nil,
               createdAt: MockBackend.date(-3), profileComplete: false, charterAcceptedAt: nil),
        Member(id: "u7", username: "khaled", fullNameAr: "خالد المصراتي", roles: [.member, .auditor], status: .paused, phone: "+218910000007",
               address: "مصراتة", createdAt: MockBackend.date(-70), profileComplete: true, charterAcceptedAt: MockBackend.date(-69)),
    ]
    private var me: Member {
        Member(id: user.id, username: user.username, fullNameAr: user.fullNameAr, roles: user.roles, status: .active, phone: "+218910000001",
               address: "حي الأندلس، طرابلس", createdAt: user.createdAt, profileComplete: user.profileComplete, charterAcceptedAt: user.charterAcceptedAt)
    }
    func invites() async throws -> [AdminInvite] { try await wait(); return adminInvites }
    func members() async throws -> [Member] { try await wait(); return [me] + others }
    func createInvite() async throws -> OneTimeLink {
        try await wait()
        let link = OneTimeLink(token: Self.token(), expiresAt: Self.date(7))
        adminInvites.insert(AdminInvite(id: UUID().uuidString, state: .active, createdAt: .now, expiresAt: link.expiresAt), at: 0)
        return link
    }
    func revokeInvite(id: String) async throws {
        try await wait()
        guard let i = adminInvites.firstIndex(where: { $0.id == id }) else { throw ServiceError(status: 404) }
        guard adminInvites[i].state == .active else { throw ServiceError(status: 409, code: adminInvites[i].state == .used ? "INVITE_USED" : "INVITE_REVOKED") }
        adminInvites[i].state = .revoked
    }
    func setRoles(userId: String, roles: [Role]) async throws {
        try await wait()
        let all = [me] + others
        guard let m = all.first(where: { $0.id == userId }) else { throw ServiceError(status: 404) }
        guard m.status == .active else { throw ServiceError(status: 409, code: "USER_NOT_ACTIVE") }
        if roles.contains(.auditor) && (roles.contains(.committee) || roles.contains(.admin)) { throw ServiceError(status: 400, code: "AUDITOR_EXCLUSIVE") }
        let committee = all.filter { $0.status == .active && $0.roles.contains(.committee) && $0.id != userId }.count + (roles.contains(.committee) ? 1 : 0)
        if committee > 5 { throw ServiceError(status: 409, code: "COMMITTEE_FULL") }
        if committee < 3 && m.roles.contains(.committee) && !roles.contains(.committee) { throw ServiceError(status: 409, code: "COMMITTEE_MINIMUM") }
        let admins = all.filter { $0.status == .active && $0.roles.contains(.admin) && $0.id != userId }.count + (roles.contains(.admin) ? 1 : 0)
        if admins < 1 { throw ServiceError(status: 409, code: "LAST_ADMIN") }
        let full = [Role.member] + roles.filter { $0 != .member }
        if userId == user.id { role = full.first { $0 != .member } ?? .member }
        else if let i = others.firstIndex(where: { $0.id == userId }) { others[i].roles = full }
    }
    func setStatus(userId: String, status: Member.Status) async throws {
        try await wait()
        guard userId != user.id else { throw ServiceError(status: 400, code: "CANNOT_DEACTIVATE_SELF") }
        guard let i = others.firstIndex(where: { $0.id == userId }) else { throw ServiceError(status: 404) }
        others[i].status = status
    }
    func passwordReset(userId: String) async throws -> OneTimeLink {
        try await wait()
        guard ([me] + others).contains(where: { $0.id == userId }) else { throw ServiceError(status: 404) }
        return OneTimeLink(token: Self.token(), expiresAt: Self.date(1))
    }
    private static func token() -> String {
        let chars = Array("abcdefghijkmnpqrstuvwxyz23456789")
        return String((0..<22).map { _ in chars.randomElement()! })
    }
}
