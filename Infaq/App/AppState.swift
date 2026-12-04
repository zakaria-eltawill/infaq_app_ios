import SwiftUI
import Observation

enum ThemePreference: String { case light, dark, system
    var scheme: ColorScheme? { self == .light ? .light : self == .dark ? .dark : nil }
}

enum Tab: String, Hashable { case home, cases, ledger, committee, me }

enum Route: Hashable {
    case caseDetail(String)
    case notifications
    case guarantor
    case committeeCase(String)
    case delivery(String)
    case outcome(String)
}

@Observable
final class AppState {
    enum Phase: Equatable { case launching, signedOut, signedIn }
    var phase: Phase = .launching
    var user: User?
    var tab: Tab = .home
    var paths: [Tab: [Route]] = [:]
    var unread = 0
    var isOnline = true
    var showDevMenu = false
    var reloadToken = UUID()
    /// Completion ceremony (`/cases/:id/complete`) — full-screen, outside the shell.
    var ceremony: CeremonyRoute?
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
        if let i = args.firstIndex(of: "-theme"), i + 1 < args.count { theme = ThemePreference(rawValue: args[i + 1]) ?? .system }
        if let i = args.firstIndex(of: "-role"), i + 1 < args.count, let r = Role(rawValue: args[i + 1]) { MockBackend.shared.role = r }
        // Test/preview deep entry: `-tab cases`, `-open case:<id>` | `-open notifications`.
        if let i = args.firstIndex(of: "-tab"), i + 1 < args.count, let t = Tab(rawValue: args[i + 1]) { tab = t }
        if let i = args.firstIndex(of: "-open"), i + 1 < args.count {
            let v = args[i + 1]
            if v.hasPrefix("case:") { paths[tab] = [.caseDetail(String(v.dropFirst(5)))] }
            else if v == "notifications" { paths[tab] = [.notifications] }
            else if v == "guarantor" { paths[tab] = [.guarantor] }
            else if v.hasPrefix("delivery:") { paths[tab] = [.guarantor, .delivery(String(v.dropFirst(9)))] }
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
        phase = user == nil ? .signedOut : .signedIn
        if user != nil { await refreshUnread() }
    }

    func signedIn(_ u: User) async { user = u; tab = .home; paths = [:]; phase = .signedIn; await refreshUnread() }

    func logout() async {
        await services.auth.logout()
        user = nil; paths = [:]; phase = .signedOut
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
