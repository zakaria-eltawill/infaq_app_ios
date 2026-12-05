import SwiftUI

/// App shell (`Xo`): native TabView (Liquid Glass tab bar on iOS 26) with one NavigationStack per tab.
/// Tabs, labels and icons are the web's; the bar itself is the platform's.
struct ShellView: View {
    @Environment(AppState.self) private var app
    @Namespace private var zoom

    private var tabs: [(Tab, String, String)] {
        var t: [(Tab, String, String)] = [(.home, "الرئيسية", "tab-home"), (.cases, "الحالات", "tab-cases"), (.ledger, "السجل", "tab-ledger")]
        if app.user?.isCommittee == true { t.append((.committee, "اللجنة", "tab-committee")) }
        t.append((.me, "دائرتي", "tab-me"))
        return t
    }

    var body: some View {
        // Setter fires on re-tap too → pop to root (web: re-tapping a tab returns to its root).
        TabView(selection: Binding(get: { app.tab }, set: { app.select($0) })) {
            ForEach(tabs, id: \.0) { tab, label, icon in
                stack(tab)
                    .tabItem { Label { Text(label) } icon: { Image("icon.\(icon)").renderingMode(.template) } }
                    .tag(tab)
                    .accessibilityIdentifier("tab.\(label)")
            }
        }
        .tint(Palette.accent)
        .sensoryFeedback(.selection, trigger: app.tab)
        .environment(\.zoomNamespace, zoom)
        .sheet(isPresented: Binding(get: { app.showDevMenu }, set: { app.showDevMenu = $0 })) { DevMenu() }
        .fullScreenCover(item: Binding(get: { app.ceremony }, set: { app.ceremony = $0 })) { r in
            CompletionView(id: r.id).environment(app)
        }
        .fullScreenCover(isPresented: Binding(get: { app.composingCase }, set: { app.composingCase = $0 })) {
            NewCaseWizard(userId: app.user?.id ?? "").environment(app)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }

    @ViewBuilder private func stack(_ tab: Tab) -> some View {
        NavigationStack(path: app.path(for: tab)) {
            root(tab)
                .navigationDestination(for: Route.self) { r in
                    switch r {
                    case .caseDetail(let id): CaseDetailView(id: id).zoomDestination(id)
                    case .notifications: NotificationsView()
                    case .guarantor: GuarantorView()
                    case .committeeCase(let id): CommitteeCaseView(id: id).zoomDestination(id)
                    case .delivery(let id): DeliveryReportView(id: id)
                    case .outcome(let id): OutcomeReportView(id: id)
                    case .editCase(let id): CaseEditView(id: id)
                    case .committeeChange(let id): CommitteeChangeView(id: id)
                    case .committeeStory(let id): StoryReviewView(id: id)
                    case .admin: AdminView()
                    }
                }
        }
    }

    @ViewBuilder private func root(_ tab: Tab) -> some View {
        switch tab {
        case .home: HomeView()
        case .cases: CasesView()
        case .ledger: LedgerView()
        case .committee: CommitteeView()
        case .me: MeView()
        }
    }
}

struct PressScale: ButtonStyle {
    var scale: CGFloat = 0.97
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? scale : 1).animation(Motion.press, value: configuration.isPressed)
    }
}

/// Logo (→ home; triple-tap → developer menu). Sits in the navigation bar without a glass capsule.
struct LogoButton: View {
    @Environment(AppState.self) private var app
    var body: some View {
        Button { app.select(.home) } label: { LogoInline(height: 28, wordmarkSize: 21).fixedSize() }
            .buttonStyle(.plain)
            .accessibilityLabel("الرئيسية")
            .simultaneousGesture(TapGesture(count: 3).onEnded { app.showDevMenu = true })
    }
}

/// Bell (web: 44 square, unread dot). On iOS 26 the toolbar wraps it in glass; it rings when unread rises.
struct BellButton: View {
    @Environment(AppState.self) private var app
    var onNotifications = false
    var body: some View {
        Button { if !onNotifications { app.push(.notifications) } } label: {
            Icon("bell", size: 20)
                .foregroundStyle(Palette.accent)
                .modifier(Ring(trigger: app.unread))
                .frame(width: 36, height: 36)
                .overlay(alignment: .topTrailing) {
                    if app.unread > 0 {
                        Circle().fill(Palette.clay).frame(width: 8, height: 8)
                            .offset(x: -6, y: 6)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(Motion.bouncy, value: app.unread)
        }
        .accessibilityLabel(app.unread > 0 ? "التنبيهات — \(app.unread) غير مقروءة" : "التنبيهات")
    }
}

/// Root toolbar: logo leading (right in RTL), bell trailing.
struct RootToolbar: ViewModifier {
    var onNotifications = false
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.toolbar {
                ToolbarItem(placement: .topBarLeading) { LogoButton() }.sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) { BellButton(onNotifications: onNotifications) }
            }
        } else {
            content.toolbar {
                ToolbarItem(placement: .topBarLeading) { LogoButton() }
                ToolbarItem(placement: .topBarTrailing) { BellButton(onNotifications: onNotifications) }
            }
        }
    }
}

/// Pushed-page note (e.g. queue ordinal): navigation subtitle on iOS 26, trailing text before.
struct PageNote: ViewModifier {
    let note: String?
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content.navigationSubtitle(note ?? "")
        } else if let note {
            content.toolbar { ToolbarItem(placement: .topBarTrailing) { Text(note).font(Typo.body(14)).foregroundStyle(Palette.faint) } }
        } else { content }
    }
}

/// Page scaffold. Root pages: brand toolbar. Pushed pages: system back button (swipe-back) + large title
/// that collapses on scroll. Content column = web main (px20, gap16).
struct Page<Content: View>: View {
    var title: String? = nil          // nil → root page
    var note: String? = nil
    var onNotifications = false
    var hideTabs = false
    @ViewBuilder var content: () -> Content
    var body: some View {
        let scroll = ScrollView {
            VStack(alignment: .leading, spacing: 16) { content() }
                .padding(.horizontal, 20).padding(.top, 4).padding(.bottom, 32)
                // Tap outside a field dismisses the keyboard (plain text has no gesture, so taps fall through to here).
                .background(Color.clear.contentShape(Rectangle()).onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                })
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.immediately)
        .background(Palette.bg.ignoresSafeArea())

        if let title {
            scroll
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.large)
                .modifier(PageNote(note: note))
                .toolbar(hideTabs ? .hidden : .automatic, for: .tabBar)
                .animation(Motion.spring, value: hideTabs)
        } else {
            scroll
                .navigationTitle("")
                .navigationBarTitleDisplayMode(.inline)
                .toolbarRole(.editor) // no back-button title on pushed pages
                .modifier(RootToolbar(onNotifications: onNotifications))
        }
    }
}

struct PlaceholderScreen: View {
    let title: String
    var root = false
    var body: some View {
        Page(title: root ? nil : title) {
            // Not yet ported. Deliberately no product copy here (no invented strings); dev-only marker.
            Text(verbatim: "TODO · \(title)").font(.system(.footnote, design: .monospaced)).foregroundStyle(Palette.faint)
                .frame(maxWidth: .infinity, minHeight: 200)
        }
    }
}
