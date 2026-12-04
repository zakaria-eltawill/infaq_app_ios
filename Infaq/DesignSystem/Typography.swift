import SwiftUI

// Font roles from the web CSS (DESIGN_SPEC §3):
//   display  --fd  Thmanyah Serif Display → fallback Markazi Text
//   body     --fu  Thmanyah Sans          → fallback Noto Sans Arabic
//   figure   --fn  Noto Sans Arabic, tabular digits
//   quran    --fq  Amiri
//   wordmark --fw  Alexandria
// Thmanyah is not bundled until its licence is confirmed (docs/OPEN_QUESTIONS.md Q1); flip `useThmanyah` then.
enum Typo {
    static let useThmanyah = false

    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        useThmanyah ? .custom("Thmanyah Serif Display", fixedSize: size).weight(weight)
                    : .custom("Markazi Text", fixedSize: size * markaziScale).weight(weight)
    }
    static func body(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        useThmanyah ? .custom("Thmanyah Sans", fixedSize: size).weight(weight)
                    : .custom("Noto Sans Arabic", fixedSize: size).weight(weight)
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
    /// Markazi Text draws noticeably smaller than Thmanyah Serif Display at the same point size.
    private static let markaziScale: CGFloat = 1.12
}

extension View {
    /// CSS `line-height` as a multiple of the font size → SwiftUI line spacing.
    func leading(_ multiple: CGFloat, size: CGFloat) -> some View {
        lineSpacing(0) // body fonts already exceed CSS leading (Noto 2.11×); per-font tuning lives at call sites
    }
    /// Applies a text style: font + colour + line height.
    func textStyle(_ font: Font, _ color: Color, size: CGFloat, leading: CGFloat = 1.6) -> some View {
        self.font(font).foregroundStyle(color).lineSpacing(max(0, (leading - 1.2) * size))
    }
}
