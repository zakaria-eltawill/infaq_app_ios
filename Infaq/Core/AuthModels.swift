import Foundation

/// `GET invites/{token}` → valid invite.
struct Invite: Equatable {
    var inviterName: String          // inviterFullName ?? inviterUsername
    var charterVersion: Int
    var charterMonth: String         // "YYYY-MM"
    var expiresAt: Date
    var inviterFirstName: String { Fmt.firstName(inviterName) }
}

/// Error body of `GET invites/{token}`: `{state: USED|REVOKED|EXPIRED, inviterFullName?…}`; 404 → unknown.
struct InviteRejection: Error, Equatable {
    enum State: Equatable { case used, revoked, expired, unknown }
    var state: State
    var inviterName: String = ""
    var inviterFirstName: String { Fmt.firstName(inviterName) }
}

/// `POST auth/register/{token}` body.
struct Registration: Equatable {
    var username: String
    var password: String
    var fullNameAr: String
    var phone: String
    var address: String
}

/// `GET auth/password-reset/{token}` → `{name?, username}`.
struct ResetInfo: Equatable { var name: String?; var username: String }

/// Profile fields (`wi`) and their validation (`Ki`, `Gi`) — shared by /register #3 and /complete-profile.
struct ProfileDraft: Equatable {
    var fullNameAr = ""
    var phone = "+218 "
    var address = ""

    /// Web `/^[ء-غـ-ْٰٱ ]{3,80}$/`: Arabic letters (ء–غ, ـ–ْ, ٰ, ٱ) and spaces, 3–80 long.
    static func isArabicName(_ s: String) -> Bool {
        let allowed: (Unicode.Scalar) -> Bool = { c in
            (0x0621...0x063A).contains(c.value) || (0x0640...0x0652).contains(c.value) || c.value == 0x0670 || c.value == 0x0671 || c == " "
        }
        return (3...80).contains(s.unicodeScalars.count) && s.unicodeScalars.allSatisfy(allowed)
    }
    /// Web `/^\+[1-9]\d{7,14}$/` (ASCII digits).
    static func isPhone(_ s: String) -> Bool {
        let u = Array(s.unicodeScalars)
        guard u.count >= 9, u.count <= 16, u[0] == "+", ("1"..."9").contains(u[1]) else { return false }
        return u.dropFirst(2).allSatisfy { ("0"..."9").contains($0) }
    }

    /// Strips spaces, dashes, dots and brackets; a leading 00 becomes +.
    static func normalisedPhone(_ s: String) -> String {
        let t = s.filter { !" \t\n-().".contains($0) }
        return t.hasPrefix("00") ? "+" + t.dropFirst(2) : t
    }
    var trimmedName: String { fullNameAr.split(whereSeparator: \.isWhitespace).joined(separator: " ") }

    struct Errors: Equatable { var fullNameAr: String?; var phone: String?; var address: String?
        var isEmpty: Bool { fullNameAr == nil && phone == nil && address == nil }
    }
    var errors: Errors {
        var e = Errors()
        if !Self.isArabicName(trimmedName) { e.fullNameAr = "اكتب اسمك الكامل بالحروف العربية." }
        if !Self.isPhone(Self.normalisedPhone(phone)) {
            e.phone = "اكتب رقم الواتساب كاملًا مع رمز الدولة — يبدأ بـ ‎+218 للأرقام الليبية."
        }
        let a = address.trimmingCharacters(in: .whitespacesAndNewlines)
        if a.count < 5 || a.count > 300 { e.address = "اكتب عنوانك: الحي والمدينة على الأقل." }
        return e
    }
}

/// Password meter (`Xi`): bars 1…4 and its label.
enum PasswordStrength {
    static let minLength = 10
    static func rate(_ p: String) -> (bars: Int, label: String) {
        if p.count < minLength { return (1, "عشرة أحرف على الأقل") }
        let u = p.unicodeScalars
        let lower = u.contains { ("a"..."z").contains($0) }, upper = u.contains { ("A"..."Z").contains($0) }
        let digit = u.contains { ("0"..."9").contains($0) }, other = u.contains { !isASCIIAlnum($0) }
        let classes = [lower, upper, digit, other].filter { $0 }.count
        if p.count >= 14 && classes >= 3 { return (4, "كلمة سرّ قوية") }
        if digit { return (3, "كلمة سرّ جيدة") }
        return (3, "كلمة سرّ جيدة — أضف رقمًا لتصير أقوى.")
    }
}

/// [a-zA-Z0-9]
func isASCIIAlnum(_ c: Unicode.Scalar) -> Bool { ("a"..."z").contains(c) || ("A"..."Z").contains(c) || ("0"..."9").contains(c) }
/// [a-zA-Z0-9_]
func isASCIIWordChar(_ c: Unicode.Scalar) -> Bool { isASCIIAlnum(c) || c == "_" }
