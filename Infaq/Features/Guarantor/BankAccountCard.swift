import SwiftUI

/// «حسابك المصرفي» (`vu`): read view, or the form (`hu`) when there is no account yet or after «غيّره».
struct BankCard: View {
    @Environment(AppState.self) private var app
    @State private var info: BankAccountInfo?
    @State private var failed = false
    @State private var editing = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("حسابك المصرفي").font(Typo.display(19)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader)
                Spacer()
                if info?.details != nil && !editing {
                    Button("غيّره") { withAnimation(Motion.spring) { editing = true } }
                        .buttonStyle(InfaqButtonStyle(variant: .text))
                        .accessibilityLabel("غيّر حسابك المصرفي")
                        .accessibilityIdentifier("bank.edit")
                }
            }
            if failed {
                VStack(alignment: .leading, spacing: 4) {
                    Text("لم تصلنا بيانات حسابك.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                    Button("جرّب مرة ثانية") { Task { await load() } }.buttonStyle(InfaqButtonStyle(variant: .text))
                }
            } else if let info {
                if let d = info.details, !editing {
                    VStack(alignment: .leading, spacing: 12) {
                        if !d.bankName.isEmpty { field("المصرف", d.bankName) }
                        if !d.holderName.isEmpty { field("صاحب الحساب", d.holderName) }
                        field("رقم الحساب", d.accountNumber, mono: true)
                        if let iban = d.iban { field("الآيبان", iban, mono: true) }
                    }
                    if d.isIncomplete { Notice(kind: .waiting, text: "أكمل اسم المصرف وصاحب الحساب، ليصل التحويل دون خطأ.") }
                } else {
                    if info.details == nil {
                        Text("بدونه لا يستطيع الأعضاء المساهمة بتحويل مصرفي.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                    }
                    BankForm(info: info,
                             onSaved: { await load(); withAnimation(Motion.spring) { editing = false } },
                             onCancel: info.details == nil ? nil : { withAnimation(Motion.spring) { editing = false } })
                        .transition(.opacity)
                }
            } else {
                VStack(spacing: 12) { Skeleton(height: 44, radius: Radius.field); Skeleton(height: 44, radius: Radius.field) }
                    .accessibilityElement().accessibilityLabel("نفتح بيانات حسابك")
            }
            LockNote("يُحفظ مشفّرًا، ويظهر للأعضاء حين تكون حالتك مفتوحة للمساهمة.")
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        .animation(Motion.spring, value: info)
        .task { await load() }
    }

    private func load() async {
        failed = false
        do { info = try await app.services.guarantor.bankAccount() } catch { failed = true }
    }

    private func field(_ k: String, _ v: String, mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(k).font(Typo.body(13)).foregroundStyle(Palette.faint)
            Text(verbatim: mono ? "\u{2068}\(v)\u{2069}" : v).font(mono ? Typo.figure(16) : Typo.body(16, .medium)).foregroundStyle(Palette.ink)
                .textSelection(.enabled)
        }
        .accessibilityElement(children: .combine)
    }
}

/// `hu`: the bank-account form.
private struct BankForm: View {
    let info: BankAccountInfo
    let onSaved: () async -> Void
    let onCancel: (() -> Void)?
    @Environment(AppState.self) private var app
    static let other = "أخرى"
    @State private var bank: String
    @State private var otherBank: String
    @State private var holder: String
    @State private var number: String
    @State private var iban: String
    @State private var attempted = false
    @State private var sending = false
    @State private var error: String?
    @State private var ibanRejected = false
    @State private var shake = 0

    init(info: BankAccountInfo, onSaved: @escaping () async -> Void, onCancel: (() -> Void)?) {
        self.info = info; self.onSaved = onSaved; self.onCancel = onCancel
        let d = info.details
        let known = d.map { $0.bankName.isEmpty || info.banks.contains($0.bankName) } ?? true
        _bank = State(initialValue: d.map { $0.bankName.isEmpty ? "" : (known ? $0.bankName : Self.other) } ?? "")
        _otherBank = State(initialValue: known ? "" : d?.bankName ?? "")
        _holder = State(initialValue: d?.holderName ?? "")
        _number = State(initialValue: d?.accountNumber ?? "")
        _iban = State(initialValue: d?.iban ?? "")
    }

    /// `mu`: spaces and dashes don't count.
    private static func compact(_ s: String) -> String { s.filter { !$0.isWhitespace && $0 != "-" } }
    private var bankName: String { (bank == Self.other ? otherBank : bank).trimmingCharacters(in: .whitespacesAndNewlines) }
    private var problems: [String: String] {
        var p: [String: String] = [:]
        if bank.isEmpty { p["bank"] = "اختر المصرف." }
        if bank == Self.other && bankName.count < 2 { p["otherBank"] = "اكتب اسم المصرف." }
        if holder.trimmingCharacters(in: .whitespacesAndNewlines).count < 3 { p["holder"] = "اكتب الاسم كما هو في المصرف." }
        let n = Self.compact(number)
        if !((5...30).contains(n.count) && n.allSatisfy { $0.isASCII && $0.isNumber }) { p["number"] = "اكتب رقم الحساب كاملًا، أرقامًا فقط." }
        if !iban.isEmpty && !Self.ibanShape(Self.compact(iban)) { p["iban"] = "الآيبان الليبي يبدأ بـ LY وبعده 23 رقمًا." }
        return p
    }
    /// `/^[A-Z]{2}\d{2}[A-Z0-9]{11,30}$/`
    private static func ibanShape(_ s: String) -> Bool {
        let c = Array(s)
        guard (15...34).contains(c.count) else { return false }
        func upper(_ x: Character) -> Bool { x.isASCII && x.isUppercase }
        func digit(_ x: Character) -> Bool { x.isASCII && x.isNumber }
        return upper(c[0]) && upper(c[1]) && digit(c[2]) && digit(c[3]) && c[4...].allSatisfy { upper($0) || digit($0) }
    }
    private func shown(_ k: String) -> String? { attempted ? problems[k] : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            BankPicker(selection: $bank, banks: info.banks + [Self.other], error: shown("bank"))
            if bank == Self.other {
                InfaqField(label: "اكتب اسم المصرف", text: Binding(get: { otherBank }, set: { otherBank = String($0.prefix(80)) }), error: shown("otherBank"))
                    .transition(.opacity)
            }
            InfaqField(label: "اسم صاحب الحساب كما هو في المصرف", text: Binding(get: { holder }, set: { holder = String($0.prefix(100)) }), error: shown("holder"))
            InfaqField(label: "رقم الحساب", text: Binding(get: { number }, set: { number = String(Fmt.westernDigits($0).prefix(40)) }),
                       error: shown("number"), ltr: true, keyboard: .numberPad)
            InfaqField(label: "الآيبان (إن وُجد)", text: Binding(get: { iban }, set: { iban = String(Fmt.westernDigits($0).uppercased().prefix(44)); ibanRejected = false }),
                       error: ibanRejected ? "في هذا الآيبان رقم غير صحيح. راجعه حرفًا حرفًا." : shown("iban"),
                       helper: "اتركه فارغًا إن لم يعطك المصرف واحدًا.", ltr: true, keyboard: .asciiCapable)
                .textInputAutocapitalization(.characters).autocorrectionDisabled()
            if let error { InlineAlert(text: error) }
            HStack(spacing: 12) {
                Button("احفظ الحساب") { Task { await save() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, loading: sending))
                    .accessibilityIdentifier("bank.save")
                if let onCancel { Button("رجوع", action: onCancel).buttonStyle(InfaqButtonStyle(variant: .text)) }
            }
            if info.details != nil {
                Text("تصل للجنة رسالة بأن بيانات حسابك تغيّرت، حمايةً لك وللمساهمين.").font(Typo.body(13)).foregroundStyle(Palette.faint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .modifier(Shake(trigger: shake))
        .sensoryFeedback(.error, trigger: shake)
        .animation(Motion.spring, value: problems.count)
        .animation(Motion.spring, value: bank)
        .animation(Motion.spring, value: error)
    }

    private func save() async {
        attempted = true
        guard !sending else { return }
        guard problems.isEmpty else { shake += 1; return }
        UIApplication.shared.endEditing()
        sending = true; error = nil
        let i = Self.compact(iban)
        do {
            try await app.services.guarantor.saveBankAccount(BankAccount(bankName: bankName, holderName: holder.trimmingCharacters(in: .whitespacesAndNewlines),
                                                                         accountNumber: Self.compact(number), iban: i.isEmpty ? nil : i))
            sending = false
            await onSaved()
            return
        } catch let e as ServiceError where e.status == 400 && !iban.isEmpty {
            ibanRejected = true
        } catch let e as ServiceError where e.offline {
            error = "لست متصلًا الآن. ما كتبته باقٍ هنا."
        } catch {
            self.error = "ما قدرنا نحفظ الحساب — جرّب مرة ثانية."
        }
        sending = false
    }
}

/// `Si` select: a field-shaped menu («اختر المصرف» until chosen).
private struct BankPicker: View {
    @Binding var selection: String
    let banks: [String]
    let error: String?
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("اسم المصرف").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
            Menu {
                Picker("اسم المصرف", selection: $selection) {
                    ForEach(banks, id: \.self) { Text($0).tag($0) }
                }
            } label: {
                HStack {
                    Text(selection.isEmpty ? "اختر المصرف" : selection).font(Typo.body(16))
                        .foregroundStyle(selection.isEmpty ? Palette.faint : Palette.ink)
                    Spacer()
                    Icon("chevron", size: 16).foregroundStyle(Palette.muted).rotationEffect(.degrees(90)).environment(\.layoutDirection, .leftToRight)
                }
                .padding(.horizontal, 16).frame(minHeight: 52)
                .background(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).fill(Palette.field))
                .overlay(RoundedRectangle(cornerRadius: Radius.field, style: .continuous)
                    .strokeBorder(error != nil ? Palette.clayInk : Palette.edge, lineWidth: 1.5))
                .contentShape(Rectangle())
            }
            .accessibilityLabel("اسم المصرف")
            .accessibilityValue(selection.isEmpty ? "اختر المصرف" : selection)
            .accessibilityIdentifier("bank.picker")
            FieldError(text: error)
        }
    }
}
