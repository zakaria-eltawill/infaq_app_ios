import SwiftUI

// Apple platform layer (HIG, iOS 26 "Liquid Glass"):
// glass belongs to the *navigation layer* that floats above content — tab bar, toolbars,
// floating actions, sheets. Content (cards, copy, brand colours) stays as the web designs it.
// Every API here degrades to materials / plain springs on iOS 17–18 and honours Reduce Motion.

// MARK: Glass surfaces

extension View {
    /// Liquid Glass on iOS 26, `.ultraThinMaterial` before.
    @ViewBuilder
    func infaqGlass<S: Shape>(in shape: S, tint: Color? = nil, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(makeGlass(tint: tint, interactive: interactive), in: shape)
        } else {
            self.background(.ultraThinMaterial, in: shape)
                .overlay(shape.stroke(Palette.rule.opacity(0.6), lineWidth: 0.5))
        }
    }

    /// Groups nearby glass shapes so they blend and morph together (iOS 26).
    @ViewBuilder
    func glassContainer(spacing: CGFloat = 12) -> some View {
        if #available(iOS 26.0, *) { GlassEffectContainer(spacing: spacing) { self } } else { self }
    }
}

@available(iOS 26.0, *)
private func makeGlass(tint: Color?, interactive: Bool) -> Glass {
    var g = Glass.regular
    if let tint { g = g.tint(tint) }
    if interactive { g = g.interactive() }
    return g
}

@available(iOS 26.0, *)
extension ToolbarContent {
    func withoutGlass() -> some ToolbarContent { self.sharedBackgroundVisibility(.hidden) }
}

/// Primary floating action: glass-prominent, tinted with the brand colour (iOS 26); the web button style before.
struct FloatingActionStyle: ButtonStyle {
    var tint: Color = Palette.gold
    var ink: Color = Palette.Green.ink
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.body(17, .bold))
            .foregroundStyle(ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .contentShape(Capsule())
            .infaqGlass(in: Capsule(), tint: tint, interactive: true)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(Motion.spring, value: configuration.isPressed)
    }
}

// MARK: Motion

extension Motion {
    /// Default interactive spring (Apple's "smooth" family): no bounce for layout, slight bounce for feedback.
    static let spring = Animation.spring(response: 0.35, dampingFraction: 0.86)
    static let bouncy = Animation.spring(response: 0.42, dampingFraction: 0.68)
    static func stagger(_ i: Int) -> Animation { riseIn.delay(Double(i) * 0.05) }
}

/// Content rises in once, staggered (web `riseIn`: translateY 8 → 0, fade). No-op with Reduce Motion.
struct RiseIn: ViewModifier {
    let order: Int
    @State private var shown = false
    @Environment(\.accessibilityReduceMotion) private var reduce
    func body(content: Content) -> some View {
        content
            .opacity(shown || reduce ? 1 : 0)
            .offset(y: shown || reduce ? 0 : 10)
            .onAppear { withAnimation(Motion.stagger(order)) { shown = true } }
    }
}

/// Cards ease in/out at the scroll edges (subtle depth while scrolling).
struct ScrollDepth: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduce
    func body(content: Content) -> some View {
        if reduce { content } else {
            content.scrollTransition(.interactive, axis: .vertical) { c, phase in
                c.opacity(phase.isIdentity ? 1 : 0.55)
                 .scaleEffect(phase.isIdentity ? 1 : 0.965, anchor: phase.value < 0 ? .bottom : .top)
            }
        }
    }
}

extension View {
    func riseIn(_ order: Int = 0) -> some View { modifier(RiseIn(order: order)) }
    func scrollDepth() -> some View { modifier(ScrollDepth()) }
}

// MARK: Zoom navigation (iOS 18+: card zooms into its detail page)

private struct ZoomNamespaceKey: EnvironmentKey { static let defaultValue: Namespace.ID? = nil }
extension EnvironmentValues {
    var zoomNamespace: Namespace.ID? {
        get { self[ZoomNamespaceKey.self] }
        set { self[ZoomNamespaceKey.self] = newValue }
    }
}

struct ZoomSource: ViewModifier {
    let id: String
    @Environment(\.zoomNamespace) private var ns
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), let ns {
            content.matchedTransitionSource(id: id, in: ns) { $0.clipShape(RoundedRectangle(cornerRadius: Radius.card)) }
        } else { content }
    }
}

struct ZoomDestination: ViewModifier {
    let id: String
    @Environment(\.zoomNamespace) private var ns
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), let ns {
            content.navigationTransition(.zoom(sourceID: id, in: ns))
        } else { content }
    }
}

extension View {
    func zoomSource(_ id: String) -> some View { modifier(ZoomSource(id: id)) }
    func zoomDestination(_ id: String) -> some View { modifier(ZoomDestination(id: id)) }
}

// MARK: Attention

/// Bell rings once when unread count rises (keyframes; skipped with Reduce Motion).
struct Ring: ViewModifier {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduce
    func body(content: Content) -> some View {
        if reduce { content } else {
            content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { c, angle in
                c.rotationEffect(.degrees(angle), anchor: .top)
            } keyframes: { _ in
                KeyframeTrack {
                    SpringKeyframe(16, duration: 0.12)
                    SpringKeyframe(-13, duration: 0.14)
                    SpringKeyframe(8, duration: 0.14)
                    SpringKeyframe(-4, duration: 0.12)
                    SpringKeyframe(0, duration: 0.2)
                }
            }
        }
    }
}
