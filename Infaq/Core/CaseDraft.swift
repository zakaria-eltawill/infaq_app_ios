import Foundation

/// New-case form (`rc`) — autosaved per user on this device (web `Oc("case:<userId>")`).
struct CaseDraft: Codable, Equatable {
    var track: Track?
    var category: Category?
    var summary = ""
    var amount = ""
    var familySize = ""
    var urgent = false
    var criticalDate: Date?
    var fullName = ""
    var phone = ""
    var address = ""
    var situation = ""
    var evidence: [String] = []
    var newEvidence: String?            // nil = the add-evidence form is closed
    var relationship = ""
    var closeRelative = false

    var isStarted: Bool { track != nil || !summary.isEmpty }

    static let stepLabels = ["النوع", "الحاجة", "أهل الحالة", "صلتك", "الأمانة"]

    /// Problems for a step (`ic`), keyed by field.
    func problems(_ step: Int) -> [String: String] {
        var p: [String: String] = [:]
        func short(_ s: String, _ n: Int) -> Bool { s.trimmingCharacters(in: .whitespacesAndNewlines).count < n }
        switch step {
        case 1:
            if track == nil { p["track"] = "اختر نوع الحالة." }
            if category == nil { p["category"] = "اختر أقرب وصف للحاجة." }
        case 2:
            if short(summary, 10) { p["summary"] = "اكتب سطرًا على الأقل: ما الحاجة، وما الذي يسدّها؟" }
            if track == .financial && Self.parseAmount(amount) == nil { p["amount"] = "اكتب المبلغ رقمًا، مثل 8000." }
            if !(Int(familySize).map { (1...50).contains($0) } ?? false) { p["familySize"] = "اكتب العدد رقمًا، من 1 إلى 50." }
            if urgent, let d = criticalDate, d < Calendar.current.startOfDay(for: .now) { p["criticalDate"] = "هذا الموعد مضى — اختر موعدًا قادمًا." }
        case 3:
            if short(fullName, 2) { p["fullName"] = "اكتب الاسم كما في الهوية." }
            if phone.filter(\.isASCIIDigit).count < 7 { p["phone"] = "اكتب رقمًا تصل به اللجنة لأهل الحالة." }
            if short(address, 5) { p["address"] = "اكتب الحي والمدينة على الأقل." }
            if short(situation, 10) { p["situation"] = "اكتب سطرًا على الأقل عن وضعهم." }
            if let n = newEvidence, !n.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { p["newEvidence"] = "أضف هذا الإثبات أو ألغه، ثم نستمر." }
        case 4:
            if short(relationship, 5) { p["relationship"] = "اكتب كيف تعرفهم، ولو بكلمات قليلة." }
        default: break
        }
        return p
    }
    func isValid(_ step: Int) -> Bool { problems(step).isEmpty }
    /// First step that still has problems (`oc`), or 5.
    var firstIncompleteStep: Int { (1...4).first { !isValid($0) } ?? 5 }

    /// `ys`: typed digits → Western, «٫» → «.», everything else dropped.
    static func normaliseNumber(_ s: String) -> String { Fmt.westernDigits(s).filter { $0.isASCII && ($0.isNumber || $0 == ".") } }
    /// `bs`: 1–8 digits, optional 1–2 decimals, > 0.
    static func parseAmount(_ s: String) -> Double? {
        let parts = s.split(separator: ".", omittingEmptySubsequences: false)
        guard (1...2).contains(parts.count), (1...8).contains(parts[0].count), parts[0].allSatisfy(\.isASCIIDigit) else { return nil }
        if parts.count == 2, !((1...2).contains(parts[1].count) && parts[1].allSatisfy(\.isASCIIDigit)) { return nil }
        guard let v = Double(s), v > 0 else { return nil }
        return v
    }
}

private extension Character {
    var isASCIIDigit: Bool { isASCII && isNumber }   // JS `\d`
}

/// Per-user draft store for the wizard.
enum CaseDraftStore {
    private static func key(_ user: String) -> String { "draft:case:\(user)" }
    static func load(_ user: String) -> CaseDraft {
        guard let d = UserDefaults.standard.data(forKey: key(user)), let v = try? JSONDecoder().decode(CaseDraft.self, from: d) else { return CaseDraft() }
        return v
    }
    static func save(_ v: CaseDraft, _ user: String) {
        if let d = try? JSONEncoder().encode(v) { UserDefaults.standard.set(d, forKey: key(user)) }
    }
    static func clear(_ user: String) { UserDefaults.standard.removeObject(forKey: key(user)) }
}

/// `GET cases/submission`
struct SubmissionStatus: Equatable { var canSubmit: Bool; var activeCases: Int; var limit: Int }

// MARK: - Case edit (`GET/PUT cases/{id}/content`)

/// A guarantor's proposed edit waiting for the committee.
struct PendingEdit: Equatable { var id: String; var proposedAt: Date; var content: CaseDraft }
/// The committee's last decision on an edit.
struct EditDecision: Equatable {
    enum Status { case approved, rejected }
    var status: Status; var reason: String?; var decidedAt: Date
}

/// `cases/{id}/content` — the case's editable text as the guarantor sees it.
struct CaseContent: Equatable {
    var caseId: String
    var version: Int
    var canEdit: Bool
    var trackLocked: Bool
    var amountLocked: Bool
    /// The committee already evaluated the case, so an edit waits for its approval.
    var needsApproval: Bool
    var confirmedAmount: Double
    var content: CaseDraft
    var pending: PendingEdit?
    var lastDecision: EditDecision?
}

extension CaseDraft {
    /// `mc`: all four steps' problems; an unchanged (possibly past) critical date is not re-checked.
    func editProblems(base: CaseDraft) -> [String: String] {
        var p: [String: String] = [:]
        for s in 1...4 { p.merge(problems(s)) { a, _ in a } }
        if criticalDate == base.criticalDate { p["criticalDate"] = nil }
        return p
    }

    /// The comparable part of the PUT body (`hc`), used to tell whether anything changed.
    struct EditBody: Equatable {
        var track: Track?; var category: Category?; var summary: String; var amount: Double?; var familySize: Int?
        var urgent: Bool; var criticalDate: Date?; var closeRelative: Bool; var relationship: String
        var fullName: String; var phone: String; var address: String; var situation: String; var evidence: [String]
    }
    func editBody(base: CaseDraft) -> EditBody {
        let amount: Double? = track == .financial ? Self.parseAmount(amount)
            : (track == base.track && base.track == .financial ? Self.parseAmount(base.amount) : nil)
        let date: Date? = urgent ? criticalDate : (base.urgent ? nil : base.criticalDate)
        func t(_ s: String) -> String { s.trimmingCharacters(in: .whitespacesAndNewlines) }
        return EditBody(track: track, category: category, summary: t(summary), amount: amount, familySize: Int(familySize),
                        urgent: urgent, criticalDate: date, closeRelative: closeRelative, relationship: t(relationship),
                        fullName: t(fullName), phone: t(phone), address: t(address), situation: t(situation), evidence: evidence)
    }
}

/// Per-key draft store for the case editor (web `Oc("edit:<uid>:<case>:<version>:<pending>")`).
enum CaseEditDraftStore {
    static func load(_ key: String) -> CaseDraft? {
        guard let d = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(CaseDraft.self, from: d)
    }
    static func save(_ v: CaseDraft, _ key: String) {
        if let d = try? JSONEncoder().encode(v) { UserDefaults.standard.set(d, forKey: key) }
    }
    static func clear(_ key: String) { UserDefaults.standard.removeObject(forKey: key) }
}
