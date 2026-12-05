import SwiftUI
import CoreText

// Font roles from the web CSS (DESIGN_SPEC §3):
//   display  --fd  Thmanyah Serif Display → fallback Markazi Text
//   body     --fu  Thmanyah Sans          → fallback Noto Sans Arabic
//   figure   --fn  Noto Sans Arabic, tabular digits
//   quran    --fq  Amiri
//   wordmark --fw  Alexandria
// Thmanyah (licence: embedding in an app is allowed, hosting the files is not) is git-ignored and copied into the
// app at build time when present; see project.yml. `useThmanyah` is true only when all five faces registered.
enum Typo {
    /// The faces the web loads, with its `font-weight` ranges (index CSS @font-face).
    private static let thmanyahFaces = ["thmanyahsans-Regular", "thmanyahsans-Medium", "thmanyahsans-Bold",
                                        "thmanyahserifdisplay-Medium", "thmanyahserifdisplay-Bold"]
    static let useThmanyah: Bool = {
        let urls = thmanyahFaces.compactMap { Bundle.main.url(forResource: $0, withExtension: "otf") }
        guard urls.count == thmanyahFaces.count else { return false }
        CTFontManagerRegisterFontURLs(urls as CFArray, .process, true, nil)
        return thmanyahFaces.allSatisfy { UIFont(name: $0, size: 12) != nil }
    }()

    /// CSS weight of a SwiftUI weight.
    private static func css(_ w: Font.Weight) -> Int {
        switch w {
        case .ultraLight: 200
        case .thin: 100
        case .light: 300
        case .medium: 500
        case .semibold: 600
        case .bold: 700
        case .heavy: 800
        case .black: 900
        default: 400
        }
    }

    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        // Serif Display: 300–650 → Medium, 651–900 → Bold.
        useThmanyah ? .custom(css(weight) <= 650 ? "thmanyahserifdisplay-Medium" : "thmanyahserifdisplay-Bold", fixedSize: size)
                    : .custom("Markazi Text", fixedSize: size * markaziScale).weight(weight)
    }
    static func body(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        // Sans: 300–450 → Regular, 451–650 → Medium, 651–900 → Bold.
        guard useThmanyah else { return .custom("Noto Sans Arabic", fixedSize: size).weight(weight) }
        let w = css(weight)
        return .custom(w <= 450 ? "thmanyahsans-Regular" : w <= 650 ? "thmanyahsans-Medium" : "thmanyahsans-Bold", fixedSize: size)
    }
    static func figure(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom("Noto Sans Arabic", fixedSize: size).weight(weight).monospacedDigit()
    }
    static func quran(_ size: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "Amiri-Bold" : "Amiri-Regular", fixedSize: size)
    }
    static func wordmark(_ size: CGFloat) -> Font {
        .custom("Alexandria", fixedSize: size).weight(.bold)
    }
    /// The face's own line height as a multiple of its size: Thmanyah 1.25×, Noto Sans Arabic 2.11×.
    static var naturalLeading: CGFloat { useThmanyah ? 1.25 : 2.11 }
    /// Default gap between wrapped lines, set once at the root: the web's body text runs at 1.8–1.9×
    /// (`--type-body-leading`, `--type-sm-leading`) ≈ 8 pt extra at 15 pt with Thmanyah. Noto needs none.
    static var lineGap: CGFloat { useThmanyah ? 8 : 0 }
    /// Markazi Text draws noticeably smaller than Thmanyah Serif Display at the same point size.
    private static let markaziScale: CGFloat = 1.12
}

extension View {
    /// CSS `line-height` as a multiple of the font size → SwiftUI line spacing.
    func leading(_ multiple: CGFloat, size: CGFloat) -> some View {
        lineSpacing(max(0, (multiple - Typo.naturalLeading) * size))
    }
    /// Applies a text style: font + colour + line height.
    func textStyle(_ font: Font, _ color: Color, size: CGFloat, leading: CGFloat = 1.6) -> some View {
        self.font(font).foregroundStyle(color).lineSpacing(max(0, (leading - 1.2) * size))
    }
}
