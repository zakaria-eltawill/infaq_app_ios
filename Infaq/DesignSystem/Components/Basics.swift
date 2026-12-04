import SwiftUI

// MARK: Icon — the web's inline SVGs, exported to the asset catalog as template vectors (no SF Symbols).
struct Icon: View {
    let name: String
    var size: CGFloat = 20
    init(_ name: String, size: CGFloat = 20) { self.name = name; self.size = size }
    var body: some View {
        Image("icon.\(name)").resizable().renderingMode(.template).frame(width: size, height: size).accessibilityHidden(true)
    }
}

// MARK: Buttons (web `R`, DESIGN_SPEC §0.4 of SCREENS.md)
enum ButtonVariant { case give, primary, secondary, tertiary, text, emergency }
enum ButtonSize { case md, lg, xl }

struct InfaqButtonStyle: ButtonStyle {
    var variant: ButtonVariant = .primary
    var size: ButtonSize? = nil
    var fullWidth = false
    var loading = false
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        return ZStack {
            configuration.label.opacity(loading ? 0 : 1)
            if loading { LoadingDots(color: fg) }
        }
        .font(Typo.body(fontSize, .semibold))
        .foregroundStyle(enabled ? fg : (isFilled ? Palette.disabledInk : Palette.disabledInk))
        .padding(.horizontal, hPad)
        .frame(minWidth: variant == .text ? 44 : nil, minHeight: minHeight)
        .frame(maxWidth: fullWidth ? .infinity : nil)
        .background(background(pressed: pressed))
        .overlay(border)
        .clipShape(RoundedRectangle(cornerRadius: Radius.button, style: .continuous))
        .scaleEffect(pressed ? 0.97 : 1)
        .animation(Motion.press, value: pressed)
        .contentShape(Rectangle())
    }

    private var isFilled: Bool { variant == .give || variant == .primary }
    private var fontSize: CGFloat { (variant == .give || variant == .primary) ? 16 : 15 }
    private var hPad: CGFloat { switch variant { case .give, .primary: 28; case .text: 8; default: 20 } }
    private var minHeight: CGFloat {
        switch size ?? (variant == .give ? .xl : variant == .primary ? .lg : variant == .secondary ? .md : nil) {
        case .xl: 56; case .lg: 52; case .md: 48; case nil: 44
        }
    }
    private var fg: Color {
        switch variant {
        case .give: Palette.onGold
        case .primary: Palette.onSolid
        case .secondary, .tertiary, .text: Palette.accent
        case .emergency: Palette.clayInk
        }
    }
    @ViewBuilder private func background(pressed: Bool) -> some View {
        if !enabled && (isFilled || variant == .emergency) { Palette.disabledBg }
        else {
            switch variant {
            case .give: pressed ? Palette.goldPress : Palette.gold
            case .primary: pressed ? Palette.solidPress : Palette.solid
            case .secondary: pressed ? Palette.panel : Color.clear
            default: Color.clear
            }
        }
    }
    @ViewBuilder private var border: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
        if !enabled && variant != .text && variant != .tertiary { shape.strokeBorder(Palette.disabledRule, lineWidth: 1) }
        else if variant == .secondary { shape.strokeBorder(Palette.accent, lineWidth: 1.5) }
        else if variant == .emergency { shape.strokeBorder(Palette.clay, lineWidth: 1.5) }
    }
}

/// Text button: accent, underlined with an `edge` rule 6 below the baseline.
struct TextLinkLabel: View {
    let text: String
    var size: CGFloat = 15
    var weight: Font.Weight = .semibold
    var body: some View {
        Text(text).font(Typo.body(size, weight)).foregroundStyle(Palette.accent)
            .padding(.bottom, 3)
            .overlay(alignment: .bottom) { Rectangle().fill(Palette.edge).frame(height: 1).offset(y: 3) }
    }
}

struct LoadingDots: View {
    var color: Color
    @State private var on = false
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3) { i in
                Circle().fill(color).frame(width: 7, height: 7)
                    .opacity(on ? 1 : 0.35)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(Double(i) * 0.16), value: on)
            }
        }
        .onAppear { on = true }
        .accessibilityLabel("جارٍ الحفظ")
    }
}

// MARK: Chip (web `G`)
enum ChipTone { case tint, solid, quiet, lock, gold }
struct Chip: View {
    let text: String
    var tone: ChipTone = .tint
    init(_ text: String, tone: ChipTone = .tint) { self.text = text; self.tone = tone }
    var body: some View {
        HStack(spacing: 6) {
            if tone == .lock { Icon("lock", size: 13) }
            Text(text).font(Typo.body(13, .medium)).lineLimit(1)
        }
        .foregroundStyle(fg)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(Capsule().fill(bg))
        .overlay { if tone == .quiet || tone == .lock { Capsule().strokeBorder(tone == .lock ? Palette.clay : Palette.edge, lineWidth: 1) } }
    }
    private var fg: Color { switch tone { case .tint: Palette.chipInk; case .solid: Palette.onSolid; case .quiet: Palette.muted; case .lock: Palette.clayInk; case .gold: Palette.onGold } }
    private var bg: Color { switch tone { case .tint: Palette.chip; case .solid: Palette.solid; case .gold: Palette.gold; default: .clear } }
}

// MARK: Card surface (`as` = paper, rule border, radius 16, shadow)
struct CardSurface: ViewModifier {
    var radius: CGFloat = Radius.card
    var fill: Color = Palette.paper
    var border: Color = Palette.rule
    func body(content: Content) -> some View {
        content
            .background(RoundedRectangle(cornerRadius: radius, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(border, lineWidth: 1))
            .modifier(CardShadow())
            .scrollDepth()
    }
}
extension View {
    func card(radius: CGFloat = Radius.card, fill: Color = Palette.paper, border: Color = Palette.rule) -> some View {
        modifier(CardSurface(radius: radius, fill: fill, border: border))
    }
}

// MARK: Section title (`is`): h2 display semibold 17 emph + note 14 faint
struct SectionTitle: View {
    let title: String
    var note: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(title).font(Typo.display(17)).foregroundStyle(Palette.emph)
            if let note { Text(note).font(Typo.body(14)).foregroundStyle(Palette.faint).monospacedDigit() }
            Spacer(minLength: 0)
        }
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: Inline notice (`li`)
enum NoticeKind { case error, offline, waiting }
struct Notice: View {
    let kind: NoticeKind
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Icon(kind == .error ? "refresh" : kind == .offline ? "wifi-off" : "clock", size: 19)
            Text(text).font(Typo.body(14)).frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(kind == .error ? Palette.clayInk : Palette.ink)
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(kind == .error ? Palette.clayWash : Palette.panel))
        .overlay { if kind == .error { RoundedRectangle(cornerRadius: Radius.row).strokeBorder(Palette.clay, lineWidth: 1) } }
        .accessibilityElement(children: .combine)
    }
}

// MARK: Skeleton block (panel shimmer)
struct Skeleton: View {
    var height: CGFloat
    var width: CGFloat? = nil
    var radius: CGFloat = Radius.row
    @State private var phase: CGFloat = -1
    var body: some View {
        RoundedRectangle(cornerRadius: radius).fill(Palette.panel)
            .frame(width: width, height: height)
            .frame(maxWidth: width == nil ? .infinity : nil, alignment: .leading)
            .overlay(
                LinearGradient(colors: [.clear, Palette.paper.opacity(0.55), .clear], startPoint: .leading, endPoint: .trailing)
                    .offset(x: phase * 300).clipShape(RoundedRectangle(cornerRadius: radius))
            )
            .onAppear { withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) { phase = 1 } }
            .accessibilityHidden(true)
    }
}

// MARK: Empty state (`Qo`)
struct EmptyStateCard: View {
    let heading: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    var body: some View {
        VStack(spacing: 14) {
            ZStack(alignment: .bottom) {
                Rectangle().fill(Palette.stem).frame(width: 3, height: 24).clipShape(Capsule())
                GrainShape().stroke(Palette.grainEmpty, lineWidth: 2).frame(width: 34, height: 56).padding(.bottom, 20)
            }
            .frame(width: 64, height: 80)
            Text(heading).font(Typo.display(22)).foregroundStyle(Palette.emph).multilineTextAlignment(.center)
            Text(message).font(Typo.body(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
                .frame(maxWidth: 320)
            if let actionTitle, let action {
                Button(actionTitle, action: action).buttonStyle(InfaqButtonStyle(variant: .secondary)).padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24).padding(.vertical, 44)
        .card()
    }
}

// MARK: Ayah frame (`Mr`)
struct AyahFrame: View {
    let ayah: Ayah
    var size: CGFloat = 17
    @Environment(\.onGreenSurface) private var green
    var body: some View {
        VStack(spacing: 10) {
            Text(ayah.text).font(Typo.quran(size)).foregroundStyle(green ? Palette.Green.ink : Palette.ink)
                .multilineTextAlignment(.center)
            Text(ayah.reference).font(Typo.body(13)).foregroundStyle(green ? Palette.Green.faint : Palette.faint).monospacedDigit()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22).padding(.top, 22).padding(.bottom, 16)
        .background(green ? Palette.Green.ink.opacity(0.06) : Palette.ayahBg)
        .overlay(alignment: .top) { Rectangle().fill(Palette.gold).frame(height: 2) }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.gold).frame(height: 2) }
    }
}

// MARK: Stepper (`Ir`) and pager dots (`ei`)
struct StepBar: View {
    let labels: [String]
    let current: Int   // 1-based
    var label = ""     // web `aria-label` of the list, e.g. «خطوات الانضمام»
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            ForEach(Array(labels.enumerated()), id: \.offset) { i, label in
                let n = i + 1
                VStack(alignment: .leading, spacing: 8) {
                    RoundedRectangle(cornerRadius: 2).fill(n <= current ? Palette.accent : Palette.edge.opacity(0.45)).frame(height: 3)
                    Text(verbatim: labels.count > 4 && n != current ? "\(n)" : "\(n) · \(label)")
                        .font(Typo.body(13, n == current ? .semibold : .medium))
                        .foregroundStyle(n == current ? Palette.accent : Palette.faint).monospacedDigit().lineLimit(1)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: label))
    }
}

struct PagerDots: View {
    let count: Int
    let index: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Capsule().fill(i == index ? Palette.accent : Palette.edge.opacity(0.5)).frame(width: i == index ? 26 : 8, height: 8)
            }
        }
        .animation(.easeOut(duration: 0.2), value: index)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "الشاشة \(index + 1) من \(count)"))
    }
}
