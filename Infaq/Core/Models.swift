import Foundation

// Shapes follow docs/API_CONTRACT.md (fields the UI reads).

enum Role: String, Codable, CaseIterable { case member = "MEMBER", committee = "COMMITTEE", auditor = "AUDITOR", admin = "ADMIN" }

struct User: Codable, Equatable {
    var id: String
    var username: String
    var fullNameAr: String?
    var roles: [Role]
    var profileComplete: Bool
    var needsCharterAcceptance: Bool
    var charterVersion: Int
    var charterMonth: String
    var charterAcceptedAt: Date?
    var createdAt: Date

    var isCommittee: Bool { roles.contains(.committee) || roles.contains(.admin) }
    var isAdmin: Bool { roles.contains(.admin) }
    var displayName: String { fullNameAr ?? username }
}

enum CaseStatus: String, Codable { case submitted = "SUBMITTED", underReview = "UNDER_REVIEW", approved = "APPROVED", focus = "FOCUS",
                                   delivering = "DELIVERING", resolved = "RESOLVED", closed = "CLOSED", rejected = "REJECTED" }
enum Track: String, Codable { case financial = "FINANCIAL", inKind = "IN_KIND_NEEDS", network = "NETWORK" }
enum Category: String, Codable, CaseIterable {
    case medical = "MEDICAL", debt = "DEBT_PRISON_RISK", poorFamily = "POOR_FAMILY", noIncome = "NO_INCOME"
    case jobSeeking = "JOB_SEEKING", mentalHealth = "MENTAL_HEALTH", other = "OTHER"
    var label: String {
        switch self {
        case .medical: "علاج"; case .debt: "دين"; case .poorFamily: "أسرة محتاجة"; case .noIncome: "بلا دخل"
        case .jobSeeking: "بحث عن عمل"; case .mentalHealth: "صحة نفسية"; case .other: "أخرى"
        }
    }
    /// Network chips `qc`.
    var networkLabel: String? { self == .jobSeeking ? "يحتاج عملًا" : self == .medical ? "يحتاج طبيبًا" : nil }
}

struct CaseItem: Codable, Identifiable, Equatable {
    var id: String
    var status: CaseStatus
    var track: Track
    var category: Category
    var summary: String
    var familySize: Int?
    var targetAmount: Double?
    var confirmedAmount: Double = 0
    var guarantorUsername: String
    var guarantorFullName: String?
    var guarantorPhone: String?
    var isEmergency = false
    /// The guarantor asked for «فكّ رقبة» (committee-visible).
    var emergencyRequested = false
    var criticalDate: Date?
    var monthsActive: Int?
    var contributorsCount = 0
    var membersCount = 0
    var queuePosition: Int?
    var effectiveScore: Double?
    var deliveryDueAt: Date?
    var deliveryReferenceCode: String?
    var outcomeStory: String?
    var isCurrentlyFocus = true
    var createdAt: Date = .now
    var closedAt: Date?
    /// Network board: this member already sent an offer.
    var viewerOffered = false

    var guarantorName: String { guarantorFullName ?? guarantorUsername }
    var percentFunded: Double { guard let t = targetAmount, t > 0 else { return 0 } ; return min(100, confirmedAmount / t * 100) }
    /// `os`: grains filled.
    var grains: Double { percentFunded / 100 * 7 }
    var remaining: Double? { targetAmount.map { max(0, $0 - confirmedAmount) } }

    /// `K(case)`: summary ≤ 60 chars is the title; otherwise a generated title and the summary becomes the body.
    var title: String {
        if summary.count <= 60 { return summary }
        if familySize == 1 { return "شخص واحد — \(category.label)" }
        if let n = familySize, n > 1 { return "عائلة من \(Plural.w(n, Plural.person)) — \(category.label)" }
        return category.label
    }
    var body: String? { summary.count <= 60 ? nil : summary }
}

enum ContributionMethod: String, Codable { case bank = "BANK_TRANSFER", cash = "CASH", inKind = "IN_KIND"
    var label: String { switch self { case .bank: "تحويل مصرفي"; case .cash: "نقدًا"; case .inKind: "عينًا" } }
    var shortLabel: String { switch self { case .bank: "تحويل"; case .cash: "نقدًا"; case .inKind: "عينًا" } }
    var icon: String { switch self { case .bank: "method-bank"; case .cash: "method-cash"; case .inKind: "method-inkind" } }
}
enum Confirmer: String, Codable { case committee = "COMMITTEE", guarantor = "GUARANTOR"
    /// `_s`
    var countsWhen: String { self == .committee ? "تُحتسب حين تؤكّدها اللجنة" : "تُحتسب حين يؤكّدها الضامن" }
}

struct MyContribution: Codable, Identifiable, Equatable {
    var id: String
    var caseId: String
    var caseSummary: String
    var method: ContributionMethod
    var amount: Double?
    var confirmedAmount: Double?
    var items: [String] = []
    var isConfirmed: Bool
    var confirmer: Confirmer
    var createdAt: Date
    var referenceCode: String?
}

struct CircleInfo: Codable, Equatable {
    var membersCount: Int
    var gaveThisMonth: Int
    var month: String
    var daysLeft: Int
}

struct AppNotification: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var body: String
    var path: String?
    var readAt: Date?
    var createdAt: Date
}

enum LedgerKind: String, Codable { case contribution = "CONTRIBUTION", disbursement = "DISBURSEMENT" }
enum LedgerState: String, Codable { case awaitingGuarantor = "AWAITING_GUARANTOR", documented = "DOCUMENTED", confirmed = "CONFIRMED" }
struct LedgerEntry: Codable, Identifiable, Equatable {
    var id: String
    var kind: LedgerKind
    var method: ContributionMethod?
    var date: Date
    var caseSummary: String
    var state: LedgerState
}
struct Ledger: Codable, Equatable {
    var month: String
    var isOpen: Bool
    var confirmedTotal: Double
    var disbursedTotal: Double
    var rolledOverTotal: Double
    var entries: [LedgerEntry]
    var matched: Int
    var mismatched: Int
}

struct Board: Codable, Equatable {
    var focus: [CaseItem]
    var emergencyReviews: [CaseItem]
    var waiting: [CaseItem]
    var network: [CaseItem]
    var completed: [CaseItem]
}

// MARK: Guarantor (`/guarantor`)

enum ContributionStatus: String, Codable { case recorded = "RECORDED", confirmed = "CONFIRMED" }

/// A contribution as its guarantor (or the committee) sees it — with the contributor's name.
struct GuarantorContribution: Codable, Identifiable, Equatable {
    var id: String
    var caseId: String
    var caseTitle: String
    var name: String
    var method: ContributionMethod
    var amount: Double?
    var confirmedAmount: Double?
    var items: [String] = []
    var status: ContributionStatus
    var viewerCanConfirm: Bool
    var confirmer: Confirmer
    var createdAt: Date
    var referenceCode: String?
}

struct Offer: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var phone: String?
    var text: String
    var createdAt: Date
}

struct Guarantee: Identifiable, Equatable {
    var c: CaseItem
    var contributions: [GuarantorContribution]
    var offers: [Offer]
    var id: String { c.id }
}

struct BankAccount: Codable, Equatable {
    var bankName: String
    var holderName: String
    var accountNumber: String
    var iban: String?
    /// Missing bank or holder: «أكمل اسم المصرف وصاحب الحساب…».
    var isIncomplete: Bool { bankName.isEmpty || holderName.isEmpty }
}

/// `GET users/me/bank-account`: the details (if any) and the banks to choose from.
struct BankAccountInfo: Equatable {
    var details: BankAccount?
    var banks: [String]
}

// MARK: Committee (`/committee`)

struct FollowUp: Identifiable, Equatable {
    var c: CaseItem
    var daysSinceFunded: Int
    var isOverdue: Bool
    var id: String { c.id }
}

struct StoryReview: Identifiable, Equatable {
    var c: CaseItem
    var guarantorName: String
    var filedAt: Date
    var id: String { c.id }
}

struct CommitteeBoard: Equatable {
    var pending: [CaseItem]                     // SUBMITTED / UNDER_REVIEW
    var changes: [CaseChange]                   // pending guarantor edits
    var ownGifts: [GuarantorContribution]       // guarantors' contributions to their own cases
    var stories: [StoryReview]
    var followUps: [FollowUp]
}

// MARK: Committee case review (`/committee/cases/:id`)

/// The committee's view of a case: identities in full (committee-only).
struct CommitteeCase: Equatable {
    var c: CaseItem
    var beneficiaryName: String?
    var address: String?
    var situation: String?
    var evidence: [String] = []
    var relation: String?
    var conflictOfInterest = false
    var emergencyRequested = false
    var scoredAt: Date?
    var deliveryNotes: String?
    var deliveredOn: Date?
    var receiptNumber: String?
    var viewerIsGuarantor = false
}

/// Five scoring axes (`ru`), 1–5, default 3.
struct ScoreAxes: Equatable {
    var severity = 3, urgency = 3, completability = 3, alternatives = 3, empowerment = 3
    var average: Double { Double(severity + urgency + completability + alternatives + empowerment) / 5 }
}


// MARK: Committee: edits, emergencies, stories

/// `GET cases/{id}/emergency`
struct EmergencyInfo: Equatable {
    var isEmergency: Bool
    var promoted: Bool
    var approvalsCount: Int
    var approvalsNeeded: Int
    var approvedByUsernames: [String]
}

/// A guarantor's edit as the committee sees it (`cases/{id}/changes`).
struct CaseChange: Identifiable, Equatable {
    enum Status: Equatable {
        case pending, approved, rejected, withdrawn, applied
        /// `yc`
        var label: String {
            switch self {
            case .pending: "ينتظر قراركم"
            case .approved: "اعتُمد"
            case .rejected: "لم يُعتمد"
            case .withdrawn: "لم يُنظر فيه"
            case .applied: "قبل التقييم"
            }
        }
        var tone: ChipTone {
            switch self { case .pending: .solid; case .approved: .tint; default: .quiet }
        }
    }
    var id: String
    var caseId: String
    var caseTitle: String
    var status: Status
    var changedFields: [String]
    var before: CaseDraft
    var after: CaseDraft
    var proposedByName: String
    var proposedAt: Date
    var decidedByName: String?
    var decidedAt: Date?
    var reason: String?
    var problem: String?
    var viewerCanDecide: Bool

    /// `cc`: field labels, in display order.
    static let fieldLabels: [(String, String)] = [
        ("track", "نوع الحالة"), ("category", "وصف الحاجة المختصر"), ("summary", "ما يقرؤه الأعضاء"),
        ("targetAmount", "المبلغ المطلوب"), ("familySize", "عدد الأفراد"), ("criticalDate", "الموعد الحرج"),
        ("emergencyRequested", "طلب فكّ رقبة"), ("fullName", "الاسم الكامل"), ("phone", "رقم الهاتف"),
        ("address", "الحي والمدينة"), ("situation", "وضع أهل الحالة"), ("evidence", "الإثباتات"),
        ("conflictOfInterest", "قريب من الدرجة الأولى"), ("conflictOfInterestNote", "صلة الضامن بأهل الحالة"),
    ]
    static func label(_ f: String) -> String { fieldLabels.first { $0.0 == f }?.1 ?? f }
    /// `lc`: fields members can read; the rest are «للجنة والضامن فقط».
    static let publicFields: Set<String> = ["track", "category", "summary", "targetAmount", "familySize", "criticalDate"]
    /// `dc`: short values shown side by side.
    static let shortFields: Set<String> = ["track", "category", "targetAmount", "familySize", "criticalDate", "emergencyRequested", "conflictOfInterest"]

    /// `fc`: a field's value as text («لم يُكتب» when empty).
    static func value(_ d: CaseDraft, _ f: String) -> String {
        let none = "لم يُكتب"
        func or(_ s: String) -> String { s.isEmpty ? none : s }
        switch f {
        case "track": return d.track.map { t in TrackLabel.of(t) } ?? none
        case "category": return d.category?.label ?? none
        case "summary": return or(d.summary)
        case "targetAmount": return CaseDraft.parseAmount(d.amount).map { "\(Fmt.amount($0)) د.ل" } ?? none
        case "familySize": return or(d.familySize)
        case "criticalDate": return d.criticalDate.map(Fmt.dayMonth) ?? none
        case "emergencyRequested": return d.urgent ? "نعم" : "لا"
        case "conflictOfInterest": return d.closeRelative ? "نعم" : "لا"
        case "fullName": return or(d.fullName)
        case "phone": return or(d.phone)
        case "address": return or(d.address)
        case "situation": return or(d.situation)
        case "conflictOfInterestNote": return or(d.relationship)
        default: return none
        }
    }
    /// Fields that differ between two drafts, in `cc` order.
    static func diff(_ a: CaseDraft, _ b: CaseDraft) -> [String] {
        fieldLabels.map(\.0).filter { f in f == "evidence" ? a.evidence != b.evidence : value(a, f) != value(b, f) }
    }
}

/// `sc`
enum TrackLabel {
    static func of(_ t: Track) -> String {
        switch t { case .financial: "حالة مالية"; case .inKind: "احتياجات عينية"; case .network: "حالة شبكة" }
    }
}

/// `GET cases/{id}/outcome-story`
struct OutcomeStory: Equatable {
    var c: CaseItem
    var notes: String
    var guarantorName: String
    var filedAt: Date
    var publishedStory: String?
    var viewerCanPublish: Bool
}

// MARK: Admin (`/admin`)

/// `GET invites`
struct AdminInvite: Identifiable, Equatable {
    enum State: Equatable { case active, used, revoked, expired }
    var id: String
    var state: State
    var createdAt: Date
    var expiresAt: Date
    var usedByName: String?
}

/// `GET users`
struct Member: Identifiable, Equatable {
    enum Status: String, Equatable { case active = "ACTIVE", paused = "PAUSED", left = "LEFT" }
    var id: String
    var username: String
    var fullNameAr: String?
    var roles: [Role]
    var status: Status
    var phone: String?
    var address: String?
    var createdAt: Date
    var profileComplete: Bool
    var charterAcceptedAt: Date?
    var displayName: String { fullNameAr ?? username }
}

/// A one-time link the server shows once (`POST invites`, `POST users/{id}/password-reset`).
struct OneTimeLink: Equatable { var token: String; var expiresAt: Date }
