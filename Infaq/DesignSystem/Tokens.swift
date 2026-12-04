import SwiftUI
import UIKit

// Colour tokens — exact values from the web CSS (docs/DESIGN_SPEC.md §1).
// Each token resolves per trait collection, so `.preferredColorScheme` (the in-app theme switch) recolours everything.
enum Palette {
    static let bg          = dyn(0xF6EFE3, 0x161715)
    static let paper       = dyn(0xFFFFFF, 0x1F211E)
    static let paper2      = dyn(0xF8F3EA, 0x232622)
    static let raised      = dyn(0xFFFFFF, 0x282B27)
    static let panel       = dyn(0xEAE3D4, 0x2E312C)
    static let field       = dyn(0xFFFFFF, 0x1A1C19)
    static let ink         = dyn(0x211D16, 0xEEE7DA)
    static let muted       = dyn(0x5A5346, 0xBDB8AB)
    static let faint       = dyn(0x6B6354, 0x96927F, contrast: (0x5A5346, 0xBDB8AB))
    static let rule        = dyn(0xE8DFCD, 0x363A35, contrast: (0x958668, 0x7A7666))
    static let edge        = dyn(0x958668, 0x7A7666)
    static let sealRing    = dyn(0xD9CDB3, 0x3E423C)
    static let emph        = dyn(0x22432F, 0xEEE7DA)
    static let accent      = dyn(0x22432F, 0x8DB59B)
    static let solid       = dyn(0x22432F, 0x8DB59B)
    static let solidPress  = dyn(0x16281D, 0x8DB59B)
    static let onSolid     = dyn(0xF6EFE3, 0x161715)
    static let chip        = dyn(0xE7EFE9, 0x2A2D29)
    static let chipInk     = dyn(0x3D5C4A, 0xBDB8AB)
    static let mist        = dyn(0x9DB5A5, 0x96927F)
    static let gold        = dyn(0xC08A2D, 0xC08A2D)
    static let goldPress   = dyn(0xA87724, 0xA87724)
    static let onGold      = dyn(0x211D16, 0x211D16)
    static let clay        = dyn(0xB4543B, 0xE08467)
    static let clayInk     = dyn(0xA4472F, 0xE08467)
    static let clayWash    = dyn(0xF8E9E2, 0x2B221E)
    static let grainEmpty  = dyn(0x958668, 0x7A7666)
    static let stem        = dyn(0x22432F, 0x8DB59B)
    static let seal        = dyn(0xF3ECDF, 0x262925)
    static let ayahBg      = dyn(0xF1EADC, 0x262925)
    static let spine       = dyn(0x22432F, 0x1C2A21)
    static let spineInk    = dyn(0xF6EFE3, 0xEEE7DA)
    static let spineMuted  = dyn(0xC9D6CB, 0xA9B8AD)
    static let scrim       = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: 0x0C0D0B, alpha: 0.62) : UIColor(hex: 0x211D16, alpha: 0.45) })
    static let disabledBg  = dyn(0xE0D2B8, 0x262925)
    static let disabledInk = dyn(0x7A6E58, 0x8A8677)
    static let disabledRule = dyn(0xC9BDA3, 0x363A35)
    static let logoBody    = dyn(0x22432F, 0xF6EFE3)
    static let holdFill    = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: 0x8DB59B, alpha: 0.22) : UIColor(hex: 0x22432F, alpha: 0.16) })

    /// `.surface-green` (splash, completion): fixed colours in both themes.
    enum Green {
        static let bg = Color(hex: 0x22432F)
        static let completionBg = Color(hex: 0x1C2A21)
        static let ink = Color(hex: 0xF6EFE3)
        static let muted = Color(hex: 0xD3DDD5)
        static let faint = Color(hex: 0xB5C4B9)
        static let spineMuted = Color(hex: 0xC9D6CB)
    }

    private static func dyn(_ light: UInt32, _ dark: UInt32, contrast: (UInt32, UInt32)? = nil) -> Color {
        Color(UIColor { t in
            if let c = contrast, t.accessibilityContrast == .high { return UIColor(hex: t.userInterfaceStyle == .dark ? c.1 : c.0) }
            return UIColor(hex: t.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
    }
}
extension Color {
    init(hex: UInt32, opacity: Double = 1) { self.init(UIColor(hex: hex, alpha: opacity)) }
}

enum Radius {
    static let chip: CGFloat = 999, field: CGFloat = 12, button: CGFloat = 12, row: CGFloat = 14
    static let card: CGFloat = 16, hero: CGFloat = 20, dialog: CGFloat = 22, sheet: CGFloat = 26
}

enum Space {
    static let s1: CGFloat = 4, s2: CGFloat = 8, s3: CGFloat = 12, s4: CGFloat = 16, s5: CGFloat = 20
    static let s6: CGFloat = 24, s7: CGFloat = 28, s8: CGFloat = 32
    static let page: CGFloat = 20, tapMin: CGFloat = 44
}

enum Motion {
    static let press = Animation.easeOut(duration: 0.12)
    static let quick = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.22)
    static let pageIn = Animation.timingCurve(0.16, 1, 0.3, 1, duration: 0.32)
    static let riseIn = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.4)
    static let grainFill = Animation.timingCurve(0.2, 0.8, 0.2, 1, duration: 0.45)
}

/// Card shadow `0 1px 2px` (light #211D160F, dark #08090873).
struct CardShadow: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View {
        content.shadow(color: scheme == .dark ? Color(hex: 0x080908, opacity: 0.45) : Color(hex: 0x211D16, opacity: 0.06), radius: 1, x: 0, y: 1)
    }
}
