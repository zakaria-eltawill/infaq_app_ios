import SwiftUI

// Geometry copied from the bundle (DESIGN_SPEC §5).

/// `.surface-green` (splash, completion ceremony): brand art recoloured per DESIGN_SPEC §2.
private struct OnGreenKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var onGreenSurface: Bool { get { self[OnGreenKey.self] } set { self[OnGreenKey.self] = newValue } }
}

/// Grain: "M0 -23 C12 -15 12 15 0 23 C-12 15 -12 -15 0 -23 Z" (Sunbula) — the logo grain is the same curve
/// scaled ×58/23, so one normalised shape (box 24×46 ⇢ fitted to rect) serves both.
struct GrainShape: Shape {
    func path(in r: CGRect) -> Path {
        // Normalised from the 24×46 box (x ±12, y ±23).
        let sx = r.width / 24, sy = r.height / 46
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.midX + x * sx, y: r.midY + y * sy) }
        var path = Path()
        path.move(to: p(0, -23))
        path.addCurve(to: p(0, 23), control1: p(12, -15), control2: p(12, 15))
        path.addCurve(to: p(0, -23), control1: p(-12, 15), control2: p(-12, -15))
        path.closeSubpath()
        return path
    }
}

/// Sunbula progress ear (`sa`): viewBox 200×210, stem x97 y45 w6 h142, 7 grains filled bottom-right first.
struct Sunbula: View {
    var filled: Double           // 0…7, fractional allowed
    var width: CGFloat = 76
    var pale = false             // glow the next grain (unconfirmed contribution)
    var grow = false             // animate grains in
    var label: String? = nil
    @Environment(\.onGreenSurface) private var green

    private static let grains: [(CGFloat, CGFloat, Double)] = [
        (125, 148, 40), (75, 148, -40), (125, 113, 40), (75, 113, -40), (123, 78, 40), (77, 78, -40), (100, 40, 0)]
    @State private var appeared = false

    var body: some View {
        let s = width / 200
        let f = max(0, min(7, filled))
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 3 * s).fill(green ? Palette.Green.ink : Palette.stem)
                .frame(width: 6 * s, height: 142 * s).offset(x: 97 * s, y: 45 * s)
            ForEach(0..<7, id: \.self) { i in
                let g = Self.grains[i]
                let frac = max(0, min(1, f - Double(i)))
                let isNext = pale && i == Int(ceil(f)) && frac == 0 && i < 7
                grain(frac: frac, next: isNext, s: s)
                    .frame(width: 24 * s, height: 46 * s)
                    .rotationEffect(.degrees(g.2))
                    .position(x: g.0 * s, y: g.1 * s)
                    .scaleEffect(grow && !appeared && frac > 0 ? 0.5 : 1)
                    .opacity(grow && !appeared && frac > 0 ? 0 : 1)
                    .animation(Motion.grainFill.delay(0.15 + Double(i) * 0.12), value: appeared)
            }
        }
        .frame(width: width, height: (width * 1.05).rounded(), alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight) // SVG geometry is absolute — never mirror
        .onAppear { appeared = true }
        .accessibilityElement()
        .accessibilityLabel(label ?? Fmt.grains(filled))
        .accessibilityAddTraits(.isImage)
    }

    @ViewBuilder private func grain(frac: Double, next: Bool, s: CGFloat) -> some View {
        ZStack {
            if frac < 1 { GrainShape().stroke(green ? Palette.Green.ink.opacity(0.35) : Palette.grainEmpty, lineWidth: 2 * s) }
            if frac > 0 {
                GrainShape().fill(Palette.gold)
                    .mask(alignment: .bottom) { Rectangle().frame(height: 46 * s * frac) }
            }
            if next {
                GrainShape().fill(Palette.gold.opacity(0.28))
                GrainShape().stroke(Palette.gold.opacity(0.7), lineWidth: 2 * s)
            }
        }
    }
}

/// Seal (`ca`): disc `seal`, inner ring inset 4.5 %, Sunbula at 66 % width.
struct Seal: View {
    var size: CGFloat
    var filled: Double
    var pale = false
    var grow = false
    var label: String? = nil
    @Environment(\.onGreenSurface) private var green
    var body: some View {
        ZStack {
            Circle().fill(green ? Palette.Green.ink.opacity(0.07) : Palette.seal)
            Circle().strokeBorder(green ? Palette.Green.ink.opacity(0.18) : Palette.sealRing, lineWidth: 1).padding(size * 0.045)
            Sunbula(filled: filled, width: (size * 0.66).rounded(), pale: pale, grow: grow, label: label)
                .padding(.top, size * 0.03)
        }
        .frame(width: size, height: size)
    }
}

/// Logo symbol (`Pr`): viewBox 140 36 232 428; stem + 6 body grains + gold tip.
struct LogoSymbol: View {
    var height: CGFloat
    var reversed = false
    static let grains: [(CGFloat, CGFloat, Double)] = [(198, 200, -40), (314, 200, 40), (192, 290, -40), (320, 290, 40), (192, 380, -40), (320, 380, 40)]
    var body: some View {
        let s = height / 428
        let body = reversed ? Palette.Green.ink : Palette.logoBody
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 10 * s).fill(body).frame(width: 20 * s, height: 316 * s).offset(x: (246 - 140) * s, y: (140 - 36) * s)
            GrainShape().fill(Palette.gold).frame(width: 60 * s, height: 116 * s).position(x: (256 - 140) * s, y: (102 - 36) * s)
            ForEach(0..<6, id: \.self) { i in
                let g = Self.grains[i]
                GrainShape().fill(body).frame(width: 60 * s, height: 116 * s)
                    .rotationEffect(.degrees(g.2)).position(x: (g.0 - 140) * s, y: (g.1 - 36) * s)
            }
        }
        .frame(width: (height * 232 / 428).rounded(), height: height, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Inline logo (`Fr`): symbol + «إنفاق» wordmark.
struct LogoInline: View {
    var height: CGFloat = 30
    var wordmarkSize: CGFloat = 22
    var body: some View {
        HStack(spacing: 10) {
            LogoSymbol(height: height)
            Text("إنفاق").font(Typo.wordmark(wordmarkSize)).foregroundStyle(Palette.emph)
        }
    }
}

/// Big lockup (`Xr`) on surface-green: symbol, «إنفاق», «INFAQ».
struct LogoLockup: View {
    var symbol: CGFloat = 128, word: CGFloat = 79, latin: CGFloat = 19
    var body: some View {
        VStack(spacing: 14) {
            LogoSymbol(height: symbol, reversed: true)
            VStack(spacing: 4) {
                Text("إنفاق").font(Typo.wordmark(word)).foregroundStyle(Palette.Green.ink)
                Text("INFAQ").font(.custom("Alexandria", fixedSize: latin).weight(.medium)).tracking(latin * 0.35)
                    .foregroundStyle(Palette.Green.spineMuted).environment(\.layoutDirection, .leftToRight)
            }
        }
    }
}

/// Single grain (`$o`), 20 wide × 1.9.
struct SingleGrain: View {
    var size: CGFloat = 20
    var pale = false
    var body: some View {
        ZStack {
            if pale {
                GrainShape().fill(Palette.gold.opacity(0.28))
                GrainShape().stroke(Palette.gold.opacity(0.7), lineWidth: 1.6)
            } else {
                GrainShape().fill(Palette.gold)
            }
        }
        .frame(width: size * 24 / 28 * 0.9, height: size * 1.9 * 0.9)
        .frame(width: size, height: size * 1.9)
        .accessibilityHidden(true)
    }
}
