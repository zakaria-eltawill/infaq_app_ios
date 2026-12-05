import Foundation

// Ports of the web formatters (SCREENS.md §0.13). Digits are always Western (the web uses en-US).
enum Fmt {
    static let months = ["يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو", "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]
    static let mascOrdinals = ["الأول", "الثاني", "الثالث", "الرابع", "الخامس", "السادس", "السابع", "الثامن", "التاسع", "العاشر", "الحادي عشر", "الثاني عشر"]
    static let femOrdinals = ["الأولى", "الثانية", "الثالثة", "الرابعة", "الخامسة", "السادسة", "السابعة", "الثامنة", "التاسعة", "العاشرة"]

    private static let intFmt: NumberFormatter = {
        let f = NumberFormatter(); f.locale = Locale(identifier: "en_US"); f.numberStyle = .decimal; f.maximumFractionDigits = 0; return f
    }()
    private static let moneyFmt: NumberFormatter = {
        let f = NumberFormatter(); f.locale = Locale(identifier: "en_US"); f.numberStyle = .decimal; f.minimumFractionDigits = 0; f.maximumFractionDigits = 2; return f
    }()

    /// `Ei`: rounded, thousands separators.
    static func amount(_ v: Double) -> String { intFmt.string(from: NSNumber(value: v.rounded())) ?? "\(Int(v))" }
    /// `vs`: 0 or 2 decimals.
    static func money(_ v: Double) -> String {
        let f = moneyFmt
        f.minimumFractionDigits = v.rounded() == v ? 0 : 2
        return f.string(from: NSNumber(value: v)) ?? "\(v)"
    }
    static func int(_ v: Int) -> String { intFmt.string(from: NSNumber(value: v)) ?? "\(v)" }

    /// `Oi("YYYY-MM")` → «ديسمبر 2026».
    static func month(_ ym: String) -> String {
        let p = ym.split(separator: "-"); guard p.count >= 2, let m = Int(p[1]), (1...12).contains(m) else { return ym }
        return "\(months[m - 1]) \(p[0])"
    }
    /// `ki(date)` → «5 ديسمبر».
    static func dayMonth(_ d: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.day, .month], from: d)
        return "\(c.day!) \(months[c.month! - 1])"
    }
    /// First name (`fi`): the first word, or the first two when the first is عبد/أبو/ابو/أم/ام
    /// or the second is الدين/الله/الإسلام/الاسلام.
    static func firstName(_ full: String) -> String {
        let w = full.split(whereSeparator: \.isWhitespace).map(String.init)
        guard let a = w.first else { return "" }
        if w.count > 1, ["عبد", "أبو", "ابو", "أم", "ام"].contains(a) || ["الدين", "الله", "الإسلام", "الاسلام"].contains(w[1]) { return "\(a) \(w[1])" }
        return a
    }
    /// `ec`: «d month YYYY».
    static func fullDate(_ d: Date) -> String {
        let c = Calendar(identifier: .gregorian).dateComponents([.year, .day, .month], from: d)
        return "\(c.day!) \(months[c.month! - 1]) \(c.year!)"
    }
    /// Arabic-Indic / Persian digits and «٫» → Western, for parsing typed amounts.
    static func westernDigits(_ s: String) -> String {
        String(s.map { ch -> Character in
            if let v = ch.unicodeScalars.first?.value, (0x0660...0x0669).contains(v) || (0x06F0...0x06F9).contains(v) {
                return Character(String(v >= 0x06F0 ? v - 0x06F0 : v - 0x0660))
            }
            return ch == "٫" ? "." : ch
        })
    }

    /// `xs` relative date.
    static func relative(_ d: Date, now: Date = .now) -> String {
        let cal = Calendar(identifier: .gregorian)
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: d), to: cal.startOfDay(for: now)).day ?? 0
        switch days {
        case ...0: return "اليوم"
        case 1: return "أمس"
        case 2: return "قبل يومين"
        case 3...10: return "قبل \(days) أيام"
        default: return dayMonth(d)
        }
    }
    /// `ji(n)` → «الشهر الثاني».
    static func monthOrdinal(_ n: Int) -> String { n >= 1 && n <= 12 ? "الشهر \(mascOrdinals[n - 1])" : "الشهر \(n)" }
    /// `B(n)` → «الثانية» / «رقم 11».
    static func queueOrdinal(_ n: Int) -> String { n >= 1 && n <= 10 ? femOrdinals[n - 1] : "رقم \(n)" }

    /// `ss`: «3 من 7 حبّات» (integer or one decimal).
    static func grains(_ n: Double) -> String {
        let v = n.rounded() == n ? "\(Int(n))" : String(format: "%.1f", n)
        return "\(v) من 7 حبّات"
    }
}

/// Arabic plural forms `W(n, forms)` with CLDR rules: one/two drop the number; few/many/other prefix it.
struct PluralForms { let one, two, few, many, other: String }
enum Plural {
    static let member = PluralForms(one: "عضو واحد", two: "عضوان", few: "أعضاء", many: "عضوًا", other: "عضو")
    static let memberAcc = PluralForms(one: "عضو واحد", two: "عضوين", few: "أعضاء", many: "عضوًا", other: "عضو")
    static let movement = PluralForms(one: "حركة واحدة", two: "حركتان", few: "حركات", many: "حركة", other: "حركة")
    static let day = PluralForms(one: "يوم واحد", two: "يومان", few: "أيام", many: "يومًا", other: "يوم")
    static let month = PluralForms(one: "شهر واحد", two: "شهران", few: "أشهر", many: "شهرًا", other: "شهر")
    static let contribution = PluralForms(one: "مساهمة واحدة", two: "مساهمتان", few: "مساهمات", many: "مساهمة", other: "مساهمة")
    static let week = PluralForms(one: "أسبوع واحد", two: "أسبوعان", few: "أسابيع", many: "أسبوعًا", other: "أسبوع")
    static let caseForm = PluralForms(one: "حالة واحدة", two: "حالتان", few: "حالات", many: "حالة", other: "حالة")
    static let caseFormAcc = PluralForms(one: "حالة واحدة", two: "حالتين", few: "حالات", many: "حالة", other: "حالة")
    static let offer = PluralForms(one: "عرض واحد", two: "عرضان", few: "عروض", many: "عرضًا", other: "عرض")
    static let person = PluralForms(one: "شخص واحد", two: "فردين", few: "أفراد", many: "فردًا", other: "فرد")

    static func w(_ n: Int, _ f: PluralForms) -> String {
        if n == 1 { return f.one }
        if n == 2 { return f.two }
        let mod = n % 100
        let form = (3...10).contains(mod) ? f.few : (11...99).contains(mod) ? f.many : f.other
        return "\(Fmt.int(n)) \(form)"
    }
}
