import Foundation
import UIKit

// Service protocols (one per API area in docs/API_CONTRACT.md). Phase 2 ships mocks; `AppConfig.dataSource = .live`
// will plug in URLSession implementations behind the same protocols.

enum DataSource { case mock, live }

enum AppConfig {
    static var dataSource: DataSource = .mock
    static let baseURL = URL(string: "https://infaaq.ly/api/v1")!
    /// UI tests run with `-uiTestReset`; iOS's strong-password autofill would overwrite typed test passwords.
    static let uiTesting = ProcessInfo.processInfo.arguments.contains("-uiTestReset")
    static var newPasswordContentType: UITextContentType? { uiTesting ? nil : .newPassword }
}

struct ServiceError: Error, Equatable { var offline = false; var status: Int? = nil; var code: String? = nil }

protocol AuthService {
    func restoreSession() async throws -> User?
    func login(username: String, password: String) async throws -> User
    func logout() async
    /// `GET invites/{token}` — throws `InviteRejection` for used/revoked/expired/unknown, `ServiceError` otherwise.
    func invite(token: String) async throws -> Invite
    /// `GET invites/{token}/username-available` — nil when the check itself failed.
    func usernameAvailable(token: String, username: String) async -> Bool?
    /// `POST auth/register/{token}` then `POST users/me/charter-acceptance` — 409 taken, 401 invite used/expired.
    func register(token: String, _ r: Registration, charterVersion: Int) async throws -> User
    /// `GET auth/password-reset/{token}` — throws when the link is invalid.
    func resetInfo(token: String) async throws -> ResetInfo
    /// `POST auth/password-reset/{token}` — 410 invalid, 429 throttled.
    func resetPassword(token: String, password: String) async throws
    /// `PUT users/me/profile`
    func updateProfile(fullNameAr: String, phone: String, address: String) async throws -> User
    /// `POST users/me/charter-acceptance`
    func acceptCharter(version: Int) async throws -> User
}
protocol CaseService {
    func focus() async throws -> CaseItem?
    func board() async throws -> Board
    func cases() async throws -> [CaseItem]
    func caseDetail(id: String) async throws -> CaseItem
    /// `POST cases/{id}/offers {offerText}` — 409 (already offered) counts as sent.
    func offer(caseId: String, text: String) async throws
    /// `GET cases/submission` — how many cases this member guarantees, and the limit.
    func submission() async throws -> SubmissionStatus
    /// `POST cases` — 400 when the limit was reached meanwhile.
    func submitCase(_ d: CaseDraft) async throws
    /// `GET cases/{id}/content` — 404/400 when this member is not the guarantor.
    func content(caseId: String) async throws -> CaseContent
    /// `PUT cases/{id}/content` — errors carry a code (VERSION_CHANGED, TRACK_LOCKED, …).
    func saveContent(caseId: String, _ d: CaseDraft, version: Int) async throws -> CaseContent
    /// `DELETE cases/{id}/content/pending`
    func withdrawEdit(caseId: String) async throws
}
struct ContributionReceipt: Equatable { var method: ContributionMethod; var amount: Double?; var items: [String]; var referenceCode: String?; var confirmer: Confirmer }
protocol ContributionService {
    func mine() async throws -> [MyContribution]
    func contribute(caseId: String, method: ContributionMethod, amount: Double?, items: [String]) async throws -> ContributionReceipt
}
protocol CircleService {
    func circle() async throws -> CircleInfo
    func ledger(month: String) async throws -> Ledger
    func cycles() async throws -> [String]
}
protocol NotificationService {
    func list() async throws -> [AppNotification]
    func unreadCount() async throws -> Int
}

protocol GuarantorService {
    func guarantees() async throws -> [Guarantee]
    func bankAccount() async throws -> BankAccountInfo
    /// `PATCH users/me/bank-account` — 400 when the IBAN does not check out.
    func saveBankAccount(_ a: BankAccount) async throws
    /// `POST contributions/{id}/confirm` — `amount` only when what arrived differs.
    func confirm(contributionId: String, amount: Double?) async throws
    /// `POST cases/{id}/delivery-report`
    func submitDelivery(caseId: String, notes: String, deliveredOn: Date, receiptNumber: String?) async throws
    /// `POST cases/{id}/outcome-report`
    func submitOutcome(caseId: String, story: String) async throws
}
protocol CommitteeService {
    func committeeBoard() async throws -> CommitteeBoard
    func committeeCase(id: String) async throws -> CommitteeCase
    /// `POST cases/{id}/score` — 409 when the guarantor edited the case meanwhile.
    func score(caseId: String, axes: ScoreAxes) async throws
    /// `PATCH cases/{id}/status` APPROVED | REJECTED (+ reason).
    func decide(caseId: String, approve: Bool, reason: String) async throws
    /// `GET cases/{id}/emergency`
    func emergency(caseId: String) async throws -> EmergencyInfo?
    /// `POST cases/{id}/emergency/flag {reason}`
    func flagEmergency(caseId: String, reason: String) async throws -> EmergencyInfo
    /// `POST cases/{id}/emergency/approve {version}`
    func approveEmergency(caseId: String) async throws -> EmergencyInfo
    /// `POST cases/{id}/demote-focus`
    func demoteFocus(caseId: String) async throws
    /// `PATCH cases/{id}/status {FOCUS}`
    func publishFocus(caseId: String) async throws
    /// `PATCH cases/{id}/status {DELIVERING}`
    func moveToDelivery(caseId: String) async throws
    /// `GET cases/{id}/changes`
    func changes(caseId: String) async throws -> [CaseChange]
    /// `POST cases/changes/{id}/approve` — 409 when the change moved on meanwhile.
    func approveChange(id: String) async throws
    /// `POST cases/changes/{id}/reject {reason}`
    func rejectChange(id: String, reason: String) async throws
    /// `GET cases/{id}/outcome-story`
    func story(caseId: String) async throws -> OutcomeStory
    /// `PUT cases/{id}/outcome-story {story}` — 403 for the case's own guarantor.
    func publishStory(caseId: String, text: String) async throws
}

/// `/admin` — errors carry a code (COMMITTEE_FULL, LAST_ADMIN, …).
protocol AdminService {
    func invites() async throws -> [AdminInvite]
    func members() async throws -> [Member]
    /// `POST invites`
    func createInvite() async throws -> OneTimeLink
    /// `DELETE invites/{id}`
    func revokeInvite(id: String) async throws
    /// `PATCH users/{id}/roles {roles}` — MEMBER is always included.
    func setRoles(userId: String, roles: [Role]) async throws
    /// `PATCH users/{id}/status`
    func setStatus(userId: String, status: Member.Status) async throws
    /// `POST users/{id}/password-reset`
    func passwordReset(userId: String) async throws -> OneTimeLink
}

/// Dependency container injected through the environment.
struct Services {
    var auth: AuthService
    var cases: CaseService
    var contributions: ContributionService
    var circle: CircleService
    var notifications: NotificationService
    var guarantor: GuarantorService
    var committee: CommitteeService
    var admin: AdminService

    static func make() -> Services {
        switch AppConfig.dataSource {
        case .mock, .live: // live clients arrive with the backend phase
            let m = MockBackend.shared
            return Services(auth: m, cases: m, contributions: m, circle: m, notifications: m, guarantor: m, committee: m, admin: m)
        }
    }
}
