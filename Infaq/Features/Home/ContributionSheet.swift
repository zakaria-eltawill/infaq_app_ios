import SwiftUI

/// Contribution sheet (`Vs`) — SCREENS.md §10. Method & details share one view; step 3 is the confirmation.
struct ContributionSheet: View {
    let c: CaseItem
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var method: ContributionMethod?
    @State private var amount = ""
    @State private var items: [String] = [""]
    @State private var tayyibat = false
    @State private var attempted = false
    @State private var loading = false
    @State private var failure: String?
    @State private var receipt: ContributionReceipt?

    private var isMine: Bool { c.guarantorUsername == app.user?.username }
    private var guarantorFirst: String { String(c.guarantorName.split(separator: " ").first ?? "") }
    private var step: Int { receipt != nil ? 3 : method != nil ? 2 : 1 }
    private var bankAvailable: Bool { false } // the mock guarantor has no bank account yet

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                if let receipt {
                    confirmation(receipt)
                        .transition(.asymmetric(insertion: .scale(scale: 0.94).combined(with: .opacity), removal: .opacity))
                } else { form.transition(.opacity) }
            }
        }
        .scrollIndicators(.hidden)
        .background(Palette.raised.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.sheet)
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 16) {
            if receipt == nil {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("مساهمتك في حالة التركيز").font(Typo.body(13)).foregroundStyle(Palette.faint)
                        Text(c.title).font(Typo.display(20)).foregroundStyle(Palette.ink).lineLimit(2)
                    }
                    Spacer()
                    Button { dismiss() } label: {
                        Icon("close", size: 18).foregroundStyle(Palette.muted).frame(width: 44, height: 44)
                            .overlay(RoundedRectangle(cornerRadius: Radius.button).strokeBorder(Palette.rule, lineWidth: 1))
                    }
                    .accessibilityLabel("إغلاق")
                }
            }
            StepBar(labels: ["الطريقة", "التفاصيل", "التأكيد"], current: step, label: "الخطوة \(step) من 3")
        }
        .padding(.horizontal, 20).padding(.top, 28).padding(.bottom, 20)
    }

    // MARK: Form
    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                Text("كيف ستساهم؟").font(Typo.display(14)).foregroundStyle(Palette.emph)
                HStack(spacing: 10) {
                    ForEach([ContributionMethod.bank, .cash, .inKind], id: \.self) { m in methodCard(m) }
                }
                if !bankAvailable { Text("التحويل غير متاح: لم يضف الضامن حسابه بعد.").font(Typo.body(13)).foregroundStyle(Palette.faint) }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)

            VStack(alignment: .leading, spacing: 18) {
                switch method {
                case nil:
                    Text("اختر الطريقة، ثم نكمل التفاصيل. لا مبلغ مقترح ولا حدّ أدنى — أنت أعلم بما تستطيع.")
                        .font(Typo.body(15)).foregroundStyle(Palette.muted)
                case .cash?:
                    HStack(spacing: 12) {
                        Text(isMine ? "المبلغ عندك أصلًا: سجّله ليظهر في السجل." : "اتفق مع \(c.guarantorName) على موعد التسليم.")
                            .font(Typo.body(15)).foregroundStyle(Palette.ink)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 18).padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.panel))
                    amountField
                case .bank?:
                    amountField
                case .inKind?:
                    itemsEditor
                    AyahFrame(ayah: .baqara267)
                    tayyibatBox
                }
                if isMine && method != nil {
                    Text("أنت ضامن هذه الحالة، فيؤكّد مساهمتك عضو آخر من اللجنة.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                }
                if let failure { Notice(kind: .error, text: failure) }
            }
            .padding(.horizontal, 20).padding(.bottom, 20)

            VStack(spacing: 12) {
                Button("سجّل المساهمة") { Task { await submit() } }
                    .buttonStyle(InfaqButtonStyle(variant: .give, size: .xl, fullWidth: true, loading: loading))
                    .disabled(method == nil)
                HStack(alignment: .top, spacing: 6) {
                    Icon("lock", size: 15)
                    Text((method == .inKind ? "ما تقدّمه" : "مبلغك") + " " + Copy.privacy).multilineTextAlignment(.center)
                }
                .font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            .padding(.horizontal, 20).padding(.bottom, 24)
        }
    }

    private func methodCard(_ m: ContributionMethod) -> some View {
        let disabled = m == .bank && !bankAvailable
        let selected = method == m
        return Button { method = m; failure = nil } label: {
            VStack(spacing: 8) {
                Icon(m.icon, size: 22).foregroundStyle(Palette.accent).frame(width: 44, height: 44)
                    .background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.chip)).opacity(disabled ? 0.5 : 1)
                Text(m.shortLabel).font(Typo.body(15, .semibold)).foregroundStyle(disabled ? Palette.faint : Palette.ink)
            }
            .frame(maxWidth: .infinity).padding(.horizontal, 8).padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: Radius.row).fill(disabled ? Palette.paper2 : Palette.paper))
            .overlay(RoundedRectangle(cornerRadius: Radius.row).strokeBorder(selected ? Palette.accent : Palette.edge, lineWidth: selected ? 2 : 1))
        }
        .buttonStyle(PressScale(scale: 0.99)).disabled(disabled)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var amountValue: Double? {
        let s = Fmt.westernDigits(amount).filter { $0.isNumber || $0 == "." }
        guard s.range(of: #"^\d{1,8}(\.\d{1,2})?$"#, options: .regularExpression) != nil, let v = Double(s), v > 0 else { return nil }
        return v
    }
    private var amountField: some View {
        InfaqField(label: "المبلغ", text: $amount, error: attempted && amountValue == nil ? "اكتب المبلغ بالأرقام، مثل 250." : nil,
                   ltr: true, suffix: "د.ل", keyboard: .decimalPad)
    }

    private var itemsEditor: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ماذا ستقدّم؟").font(Typo.display(14)).foregroundStyle(Palette.emph)
            ForEach(items.indices, id: \.self) { i in
                HStack {
                    TextField("", text: $items[i], prompt: Text(i == 0 ? "أرز 25 كغ" : "صنف آخر").foregroundStyle(Palette.faint))
                        .font(Typo.body(16)).foregroundStyle(Palette.ink).frame(height: 50)
                    if items.count > 1 {
                        Button { items.remove(at: i) } label: { Icon("close", size: 16).foregroundStyle(Palette.faint).frame(width: 44, height: 44) }
                            .accessibilityLabel(items[i].isEmpty ? "حذف الصنف \(i + 1)" : "حذف \(items[i])")
                    }
                }
                .padding(.leading, 16).padding(.trailing, 4)
                .background(RoundedRectangle(cornerRadius: Radius.field).fill(Palette.field))
                .overlay(RoundedRectangle(cornerRadius: Radius.field).strokeBorder(Palette.edge, lineWidth: 1))
            }
            if items.count < 30 {
                Button { items.append("") } label: {
                    HStack(spacing: 6) { Icon("plus", size: 18); Text("أضف صنفًا").font(Typo.body(15, .semibold)) }.foregroundStyle(Palette.accent)
                }
                .frame(minHeight: 44)
            }
            if attempted && items.allSatisfy({ $0.trimmingCharacters(in: .whitespaces).isEmpty }) {
                Text("اكتب صنفًا واحدًا على الأقل.").font(Typo.body(13)).foregroundStyle(Palette.clayInk)
            }
        }
    }

    private var tayyibatBox: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { tayyibat.toggle() } label: {
                HStack(spacing: 16) {
                    ZStack {
                        Circle().fill(Palette.seal)
                        if tayyibat { GrainShape().fill(Palette.gold).frame(width: 16, height: 30) }
                        else { GrainShape().stroke(Palette.grainEmpty, lineWidth: 1.6).frame(width: 16, height: 30) }
                    }
                    .frame(width: 52, height: 52)
                    .overlay { if tayyibat { Circle().stroke(Palette.gold, lineWidth: 1).padding(-5) } }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("أشهد أنها من الطيّبات التي أرضاها لنفسي").font(Typo.display(16)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                        Text("شهادتك بينك وبين الله — نحفظها ولا نعرضها.").font(Typo.body(13)).foregroundStyle(Palette.faint)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 18).padding(.vertical, 16)
                .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper))
                .overlay(RoundedRectangle(cornerRadius: Radius.row).strokeBorder(tayyibat ? Palette.gold : Palette.edge, lineWidth: 1.5))
            }
            .buttonStyle(PressScale(scale: 0.99))
            .accessibilityAddTraits(tayyibat ? [.isButton, .isSelected] : .isButton)
            if attempted && !tayyibat { Text("بقيت شهادتك أنها من الطيّبات.").font(Typo.body(13)).foregroundStyle(Palette.clayInk) }
        }
    }

    private func submit() async {
        attempted = true
        guard let method else { return }
        let cleanItems = items.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if method == .inKind { guard !cleanItems.isEmpty, tayyibat else { return } } else { guard amountValue != nil else { return } }
        loading = true; defer { loading = false }
        do {
            let r = try await app.services.contributions.contribute(caseId: c.id, method: method, amount: method == .inKind ? nil : amountValue, items: cleanItems)
            withAnimation(Motion.bouncy) { receipt = r }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } catch let e as ServiceError {
            failure = e.offline ? "لست متصلًا الآن. ما كتبته باقٍ هنا، أعد المحاولة حين يعود الاتصال."
                : e.status == 400 ? "لم تعد هذه الحالة تستقبل مساهمات الآن. أغلق الورقة وحدّث الصفحة." : "ما قدرنا نحفظ مساهمتك — جرّب مرة ثانية."
        } catch { failure = "ما قدرنا نحفظ مساهمتك — جرّب مرة ثانية." }
    }

    // MARK: Confirmation
    private func confirmation(_ r: ContributionReceipt) -> some View {
        VStack(spacing: 20) {
            VStack(spacing: 10) {
                Seal(size: 196, filled: c.grains, pale: true, grow: true)
                Text("حبّتك \(r.confirmer.countsWhen)").font(Typo.body(14)).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            }
            Text("وصلت مساهمتك، بارك الله فيك").font(Typo.display(28)).foregroundStyle(Palette.emph).multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 4) {
                statusRow(done: true, title: "سجّلتها", sub: "الآن")
                Rectangle().fill(Palette.edge.opacity(0.5)).frame(width: 2, height: 18).padding(.leading, 11)
                statusRow(done: false, title: r.confirmer == .committee ? "بانتظار تأكيد اللجنة" : "بانتظار تأكيد الضامن",
                          sub: r.confirmer == .committee ? "أنت ضامن هذه الحالة، فيؤكّدها عضو آخر من اللجنة. يصلك تنبيه حين تُؤكَّد." : "يصلك تنبيه حين يؤكّدها \(guarantorFirst)")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .contain).accessibilityLabel("حالة المساهمة")
            if let ref = r.referenceCode {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("رقم المرجع — احفظه لنفسك").font(Typo.body(13)).foregroundStyle(Palette.muted)
                        Text(ref).font(Typo.figure(24, .medium)).foregroundStyle(Palette.ink).textSelection(.enabled)
                            .environment(\.layoutDirection, .leftToRight)
                    }
                    Spacer()
                    CopyButton(text: ref)
                }
                .padding(.horizontal, 18).padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.panel))
            }
            HStack(alignment: .top, spacing: 6) {
                Icon("lock", size: 15)
                Text("الصدقة سرّ — لا مشاركة ولا إعلان. " + (r.method == .inKind ? "ما قدّمته" : "مبلغك") + " " + Copy.privacy)
            }
            .font(Typo.body(14)).foregroundStyle(Palette.faint)
            AyahFrame(ayah: .baqara274, size: 18)
            VStack(spacing: 8) {
                Button("تمّ") { dismiss() }.buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true))
                Button {
                    dismiss(); app.tab = .me
                } label: { TextLinkLabel(text: "عرض مساهماتي") }.buttonStyle(.plain).frame(minHeight: 44)
            }
        }
        .padding(.horizontal, 20).padding(.bottom, 24)
    }

    private func statusRow(done: Bool, title: String, sub: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                if done { Circle().fill(Palette.solid); Icon("check", size: 13).foregroundStyle(Palette.onSolid) }
                else { Circle().strokeBorder(Palette.edge, lineWidth: 1.5); Circle().fill(Palette.edge).frame(width: 8, height: 8) }
            }
            .frame(width: 24, height: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.body(15, done ? .semibold : .medium)).foregroundStyle(done ? Palette.ink : Palette.muted)
                Text(sub).font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
        }
    }
}

struct CopyButton: View {
    let text: String
    @State private var copied = false
    var body: some View {
        Button {
            UIPasteboard.general.string = text; copied = true
            Task { try? await Task.sleep(for: .seconds(2)); copied = false }
        } label: {
            HStack(spacing: 6) { Icon(copied ? "check" : "copy", size: 17); Text(copied ? "نُسخ" : "انسخ") }
                .font(Typo.body(14, .semibold)).foregroundStyle(Palette.accent)
                .padding(.horizontal, 14).frame(minHeight: 44)
                .background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.paper))
                .overlay(RoundedRectangle(cornerRadius: Radius.button).strokeBorder(Palette.edge, lineWidth: 1))
        }
        .buttonStyle(PressScale())
    }
}

enum Copy {
    /// `gs`
    static let privacy = "يظهر لك وللضامن، وللجنة والمدقّق والإدارة للتحقّق فقط — لا يُعلن في السجل أبدًا."
}
