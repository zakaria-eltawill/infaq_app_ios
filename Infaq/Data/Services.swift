import Foundation

// Service protocols (one per API area in docs/API_CONTRACT.md). Phase 2 ships mocks; `AppConfig.dataSource = .live`
// will plug in URLSession implementations behind the same protocols.

enum DataSource { case mock, live }

enum AppConfig {
    static var dataSource: DataSource = .mock
    static let baseURL = URL(string: "https://infaaq.ly/api/v1")!
}

struct ServiceError: Error, Equatable { var offline = false; var status: Int? = nil; var code: String? = nil }

protocol AuthService {
    func restoreSession() async throws -> User?
    func login(username: String, password: String) async throws -> User
    func logout() async
}
protocol CaseService {
    func focus() async throws -> CaseItem?
    func board() async throws -> Board
    func cases() async throws -> [CaseItem]
    func caseDetail(id: String) async throws -> CaseItem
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
    func bankAccount() async throws -> BankAccount?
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

    static func make() -> Services {
        switch AppConfig.dataSource {
        case .mock, .live: // live clients arrive with the backend phase
            let m = MockBackend.shared
            return Services(auth: m, cases: m, contributions: m, circle: m, notifications: m, guarantor: m, committee: m)
        }
    }
}
