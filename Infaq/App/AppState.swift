import SwiftUI
import Observation

enum ThemePreference: String { case light, dark, system
    var scheme: ColorScheme? { self == .light ? .light : self == .dark ? .dark : nil }
}

enum Tab: String, Hashable { case home, cases, ledger, committee, me }

/// Signed-out routes (`/login`, `/join/:token`, `/register/:token`, `/reset/:token`).
enum AuthRoute: Equatable {
    case login, join(String), register(String), reset(String)
    init?(arg: String) {
        let p = arg.split(separator: ":", maxSplits: 1).map(String.init)
        guard p.count == 2, !p[1].isEmpty else { return nil }
        switch p[0] { case "join": self = .join(p[1]); case "register": self = .register(p[1]); case "reset": self = .reset(p[1]); default: return nil }
    }
}

enum Route: Hashable {
    case caseDetail(String)
    case notifications
    case guarantor
    case committeeCase(String)
    case delivery(String)
    case outcome(String)
    case editCase(String)
    case committeeChange(String)
    case committeeStory(String)
    case admin
}

@Observable
final class AppState {
    /// Signed-out screens are `authRoute`; signed-in users pass the landing gates (`Ar`) before the shell.
    enum Phase: Equatable { case launching, signedOut, completeProfile, charter, onboarding, signedIn }
    var phase: Phase = .launching
    var authRoute: AuthRoute = .login
    var user: User?
    var tab: Tab = .home
    var paths: [Tab: [Route]] = [:]
    var unread = 0
    var isOnline = true
    var showDevMenu = false
    var reloadToken = UUID()
    /// Completion ceremony (`/cases/:id/complete`) — full-screen, outside the shell.
    var ceremony: CeremonyRoute?
    /// New-case wizard (`/cases/new`) — a full-screen cover over the shell.
    var composingCase = false
    /// Cases screen segment, shared so other screens can deep-link to «المكتملة».
    var casesTab: CasesTab = .queue

    /// Mirrors `localStorage["infaq:theme"]`: absent ⇒ follow the system.
    var theme: ThemePreference {
        didSet { theme == .system ? UserDefaults.standard.removeObject(forKey: "infaq:theme") : UserDefaults.standard.set(theme.rawValue, forKey: "infaq:theme") }
    }

    let services: Services

    init(services: Services = .make()) {
        self.services = services
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset"), let id = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: id)   // drafts, theme — clean slate per UI test
        }
        self.theme = ThemePreference(rawValue: UserDefaults.standard.string(forKey: "infaq:theme") ?? "") ?? .system
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-uiTestSignedIn") { MockBackend.shared.signedIn = true }
        if args.contains("-uiTestEmpty") { MockBackend.shared.scenario = .empty }
        if let i = args.firstIndex(of: "-caseLimit"), i + 1 < args.count, let n = Int(args[i + 1]) { MockBackend.shared.caseLimit = n }
        if let i = args.firstIndex(of: "-profile"), i + 1 < args.count {
            if args[i + 1] == "incomplete" { MockBackend.shared.profileComplete = false }
            if args[i + 1] == "charter" { MockBackend.shared.needsCharter = true }
        }
        if let i = args.firstIndex(of: "-theme"), i + 1 < args.count { theme = ThemePreference(rawValue: args[i + 1]) ?? .system }
        if let i = args.firstIndex(of: "-role"), i + 1 < args.count, let r = Role(rawValue: args[i + 1]) { MockBackend.shared.role = r }
        // Test/preview deep entry: `-tab cases`, `-open case:<id>` | `-open notifications`.
        if let i = args.firstIndex(of: "-tab"), i + 1 < args.count, let t = Tab(rawValue: args[i + 1]) { tab = t }
        if let i = args.firstIndex(of: "-open"), i + 1 < args.count {
            let v = args[i + 1]
            if let r = AuthRoute(arg: v) { authRoute = r }
            else if v == "onboarding" { pendingOnboarding = true }
            else if v == "new-case" { composingCase = true }
            else if v.hasPrefix("case:") { paths[tab] = [.caseDetail(String(v.dropFirst(5)))] }
            else if v == "notifications" { paths[tab] = [.notifications] }
            else if v == "admin" { paths[tab] = [.admin] }
            else if v == "guarantor" { paths[tab] = [.guarantor] }
            else if v.hasPrefix("delivery:") { paths[tab] = [.guarantor, .delivery(String(v.dropFirst(9)))] }
            else if v.hasPrefix("change:") { paths[tab] = [.committeeChange(String(v.dropFirst(7)))] }
            else if v.hasPrefix("story:") { paths[tab] = [.committeeStory(String(v.dropFirst(6)))] }
            else if v.hasPrefix("edit:") { paths[tab] = [.caseDetail(String(v.dropFirst(5))), .editCase(String(v.dropFirst(5)))] }
            else if v.hasPrefix("outcome:") { paths[tab] = [.guarantor, .outcome(String(v.dropFirst(8)))] }
            else if v.hasPrefix("review:") { paths[tab] = [.committeeCase(String(v.dropFirst(7)))] }
            else if v.hasPrefix("complete:") { ceremony = CeremonyRoute(id: String(v.dropFirst(9))) }
        }
    }

    func boot(minimumSplash: Duration = .zero) async {
        let clock = ContinuousClock(), start = clock.now
        let restored = try? await services.auth.restoreSession()
        let elapsed = start.duration(to: clock.now)
        if elapsed < minimumSplash { try? await Task.sleep(for: minimumSplash - elapsed) }
        user = restored ?? nil
        guard let u = user else { phase = .signedOut; return }
        if pendingOnboarding { pendingOnboarding = false; phase = .onboarding } else { land(u) }
        await refreshUnread()
    }
    /// Test/preview entry straight into onboarding (`-open onboarding`).
    private var pendingOnboarding = false

    /// Landing (`Ar`): incomplete profile → complete-profile; charter pending → charter; else home.
    func land(_ u: User) {
        user = u
        phase = !u.profileComplete ? .completeProfile : u.needsCharterAcceptance ? .charter : .signedIn
    }

    func signedIn(_ u: User) async { tab = .home; paths = [:]; land(u); await refreshUnread() }

    /// After registration or signing the charter at `/charter`: the four onboarding screens, then home.
    func startOnboarding(_ u: User) { user = u; phase = .onboarding }
    func finishOnboarding() { tab = .home; paths = [:]; phase = .signedIn }

    func logout() async {
        await services.auth.logout()
        user = nil; paths = [:]; authRoute = .login; phase = .signedOut
    }

    /// Invite and reset links: `https://infaaq.ly/join/<token>`, `/register/<token>`, `/reset/<token>`.
    func open(_ url: URL) {
        let parts = url.pathComponents.filter { $0 != "/" }
        guard parts.count == 2, let r = AuthRoute(arg: "\(parts[0]):\(parts[1])") else { return }
        guard phase == .signedOut || phase == .launching else { return }   // web: public routes, but a signed-in session stays put
        authRoute = r
    }

    func refreshUnread() async { unread = (try? await services.notifications.unreadCount()) ?? unread }

    func path(for tab: Tab) -> Binding<[Route]> {
        Binding(get: { self.paths[tab] ?? [] }, set: { self.paths[tab] = $0 })
    }
    func push(_ r: Route) { paths[tab, default: []].append(r) }
    func pop() { if !(paths[tab] ?? []).isEmpty { paths[tab]!.removeLast() } }
    func select(_ t: Tab) {
        if tab == t { paths[t] = [] } // re-tap pops to root
        tab = t
    }
}
