import SwiftUI

/// Shared namespace so the splash symbol can travel into the login header.
private struct BrandNamespaceKey: EnvironmentKey { static let defaultValue: Namespace.ID? = nil }
extension EnvironmentValues {
    var brandNamespace: Namespace.ID? {
        get { self[BrandNamespaceKey.self] }
        set { self[BrandNamespaceKey.self] = newValue }
    }
}

extension View {
    /// Marks the brand symbol so it morphs between splash and login (no-op without a namespace).
    @ViewBuilder func brandSymbolGeometry(_ ns: Namespace.ID?) -> some View {
        if let ns { self.matchedGeometryEffect(id: "brand.symbol", in: ns) } else { self }
    }
}

/// Splash (`ti`) on surface-green. Sequence:
/// stem grows → body grains open in pairs from the bottom → gold tip lands with a glow →
/// wordmark rises → INFAQ settles its tracking → loading dots (web: after 1 s).
/// With Reduce Motion everything is shown at once.
struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduce
    @Environment(\.brandNamespace) private var ns
    @State private var stem = false
    @State private var pairs = 0          // 0…3 grain pairs shown (bottom first)
    @State private var tip = false
    @State private var glow = false
    @State private var word = false
    @State private var latin = false
    @State private var dots = false
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Soft light behind the symbol, so the green has depth.
            RadialGradient(colors: [Color.white.opacity(glow ? 0.10 : 0.04), .clear], center: .init(x: 0.5, y: 0.38),
                           startRadius: 10, endRadius: 320)
                .ignoresSafeArea()
                .animation(.easeOut(duration: 1.2), value: glow)

            VStack(spacing: 14) {
                AnimatedSymbol(height: 128, stem: stem, pairs: pairs, tip: tip, glow: glow)
                    .brandSymbolGeometry(ns)
                VStack(spacing: 4) {
                    Text("إنفاق").font(Typo.wordmark(79)).foregroundStyle(Palette.Green.ink)
                        .opacity(word ? 1 : 0).offset(y: word ? 0 : 14)
                    Text("INFAQ").font(.custom("Alexandria", fixedSize: 19).weight(.medium))
                        .tracking(latin ? 19 * 0.35 : 19 * 0.9)
                        .foregroundStyle(Palette.Green.spineMuted)
                        .environment(\.layoutDirection, .leftToRight)
                        .opacity(latin ? 1 : 0)
                }
                HStack(spacing: 10) {
                    ForEach(0..<3, id: \.self) { i in
                        Circle().fill(Palette.Green.ink).frame(width: 8, height: 8)
                            .opacity(pulse ? 0.9 : [0.9, 0.5, 0.25][i])
                            .animation(.easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.18), value: pulse)
                    }
                }
                .padding(.top, 38)
                .opacity(dots ? 1 : 0)
            }
            .padding(.bottom, 80)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.Green.bg.ignoresSafeArea())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("إنفاق — جارٍ التحميل")
        .task { await play() }
    }

    private func play() async {
        if reduce {
            stem = true; pairs = 3; tip = true; word = true; latin = true; dots = true
            return
        }
        func at(_ ms: Int, _ anim: Animation, _ change: @escaping () -> Void) async {
            try? await Task.sleep(for: .milliseconds(ms))
            withAnimation(anim, change)
        }
        // Paced so each beat reads on its own (≈2.4 s to the full lockup), then it holds.
        await at(250, .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.7)) { stem = true }
        await at(450, Motion.bouncy) { pairs = 1 }
        for _ in 0..<2 { await at(220, Motion.bouncy) { pairs += 1 } }
        await at(300, .spring(response: 0.5, dampingFraction: 0.55)) { tip = true }
        withAnimation(.easeOut(duration: 0.6)) { glow = true }
        await at(350, .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.6)) { word = true }
        await at(250, .timingCurve(0.16, 1, 0.3, 1, duration: 0.9)) { latin = true }
        await at(600, .easeOut(duration: 0.4)) { dots = true }
        pulse = true
        try? await Task.sleep(for: .milliseconds(900))
        withAnimation(.easeOut(duration: 1.2)) { glow = false }
    }
}

/// Logo symbol (`Pr`) whose parts can be revealed one by one. Geometry identical to `LogoSymbol`.
struct AnimatedSymbol: View {
    var height: CGFloat
    var stem: Bool
    var pairs: Int
    var tip: Bool
    var glow: Bool

    var body: some View {
        let s = height / 428
        let ink = Palette.Green.ink
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10 * s).fill(ink)
                .frame(width: 20 * s, height: 316 * s)
                .scaleEffect(x: 1, y: stem ? 1 : 0.001, anchor: .bottom)
                .offset(x: (246 - 140) * s, y: (140 - 36) * s)
            // Gold tip, with a short glow when it lands.
            ZStack {
                Circle().fill(Palette.gold).frame(width: 90 * s, height: 90 * s).blur(radius: 18 * s)
                    .opacity(glow ? 0.65 : 0)
                GrainShape().fill(Palette.gold).frame(width: 60 * s, height: 116 * s)
            }
            .scaleEffect(tip ? 1 : 0.2)
            .opacity(tip ? 1 : 0)
            .offset(y: tip ? 0 : -40 * s)
            .position(x: (256 - 140) * s, y: (102 - 36) * s)
            ForEach(0..<6, id: \.self) { i in
                let g = LogoSymbol.grains[i]
                // Pairs open bottom-first: indices 4–5, then 2–3, then 0–1.
                let shown = pairs >= 3 - i / 2
                GrainShape().fill(ink).frame(width: 60 * s, height: 116 * s)
                    .scaleEffect(shown ? 1 : 0.3, anchor: .center)
                    .rotationEffect(.degrees(shown ? g.2 : 0))
                    .opacity(shown ? 1 : 0)
                    .position(x: (g.0 - 140) * s, y: (g.1 - 36) * s)
            }
        }
        .frame(width: (height * 232 / 428).rounded(), height: height, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}
