import SwiftUI

@main
struct InfaqApp: App {
    @State private var app = AppState()

    init() { Self.configurePlatformChrome() }

    /// UIKit-backed chrome (nav bar, tab bar) must also be RTL and use the brand faces.
    /// Only text attributes are set — backgrounds stay system so iOS 26 keeps Liquid Glass + scroll-edge effects.
    private static func configurePlatformChrome() {
        UIView.appearance().semanticContentAttribute = .forceRightToLeft
        // Same weight→face mapping as Typo (the web CSS @font-face ranges).
        func thmanyah(_ name: String, _ size: CGFloat) -> UIFont? { Typo.useThmanyah ? UIFont(name: name, size: size) : nil }
        func display(_ size: CGFloat, _ w: UIFont.Weight) -> UIFont {
            if let f = thmanyah(w.rawValue <= UIFont.Weight.semibold.rawValue ? "thmanyahserifdisplay-Medium" : "thmanyahserifdisplay-Bold", size) { return f }
            let d = UIFontDescriptor(fontAttributes: [.family: "Markazi Text", .traits: [UIFontDescriptor.TraitKey.weight: w]])
            return UIFont(descriptor: d, size: size)
        }
        func body(_ size: CGFloat, _ w: UIFont.Weight) -> UIFont {
            let face = w.rawValue < UIFont.Weight.medium.rawValue ? "thmanyahsans-Regular"
                     : w.rawValue <= UIFont.Weight.semibold.rawValue ? "thmanyahsans-Medium" : "thmanyahsans-Bold"
            if let f = thmanyah(face, size) { return f }
            let d = UIFontDescriptor(fontAttributes: [.family: "Noto Sans Arabic", .traits: [UIFontDescriptor.TraitKey.weight: w]])
            return UIFont(descriptor: d, size: size)
        }
        let emph = UIColor(Palette.emph)
        let nav = UINavigationBar.appearance()
        nav.largeTitleTextAttributes = [.font: display(34, .semibold), .foregroundColor: emph]
        nav.titleTextAttributes = [.font: display(21, .semibold), .foregroundColor: emph]
        let item = UITabBarItem.appearance()
        item.setTitleTextAttributes([.font: body(11, .medium)], for: .normal)
        item.setTitleTextAttributes([.font: body(11, .semibold)], for: .selected)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .lineSpacing(Typo.lineGap)
                .environment(\.layoutDirection, .rightToLeft)
                .environment(\.locale, Locale(identifier: "ar"))
                .preferredColorScheme(app.theme.scheme)
                .tint(Palette.accent)
        }
    }
}

struct RootView: View {
    @Environment(AppState.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduce
    @Namespace private var brand

    var body: some View {
        ZStack {
            switch app.phase {
            case .launching: SplashView().transition(.opacity)
            case .signedOut: AuthRouter().transition(.opacity)
            case .completeProfile: CompleteProfileView().transition(.opacity)
            case .charter: CharterGateView().transition(.opacity)
            case .onboarding: OnboardingView().transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .signedIn: ShellView().transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        // The splash symbol travels into the login header (matched geometry) on this spring.
        .environment(\.brandNamespace, brand)
        .animation(reduce ? .easeOut(duration: 0.2) : .spring(response: 0.7, dampingFraction: 0.86), value: app.phase)
        .task { await app.boot(minimumSplash: Self.splashDuration(reduce: reduce)) }
        .onOpenURL { app.open($0) }
    }

    /// The splash intro builds for ≈3.2 s, then the full lockup holds for about a second before moving on.
    /// Shorter with Reduce Motion (everything is shown at once); skipped in UI tests.
    static func splashDuration(reduce: Bool) -> Duration {
        if ProcessInfo.processInfo.arguments.contains("-uiTestReset") { return .zero }
        return reduce ? .milliseconds(1500) : .milliseconds(4300)
    }
}

/// Signed-out routes: `/login`, `/join/:token`, `/register/:token`, `/reset/:token`.
struct AuthRouter: View {
    @Environment(AppState.self) private var app
    @Environment(\.accessibilityReduceMotion) private var reduce
    var body: some View {
        ZStack {
            switch app.authRoute {
            case .login: LoginView()
            case .join(let t): JoinFlowView(token: t)
            case .register(let t): JoinFlowView(token: t, startAtRegister: true)
            case .reset(let t): ResetPasswordView(token: t)
            }
        }
        .transition(.opacity)
        .animation(reduce ? .easeOut(duration: 0.2) : Motion.spring, value: app.authRoute)
    }
}
