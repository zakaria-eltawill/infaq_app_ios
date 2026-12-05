import SwiftUI

/// `/guarantor` «ضماناتي» (`Pu`) — SCREENS.md §20.
struct GuarantorView: View {
    @Environment(AppState.self) private var app
    @State private var items: [Guarantee]?
    @State private var failed = false
    @State private var bank: BankAccount??

    /// `bu`: active statuses, in this order.
    private static let active: [CaseStatus] = [.focus, .delivering, .resolved, .approved, .underReview, .submitted]

    var body: some View {
        let current = (items ?? []).filter { Self.active.contains($0.c.status) }
            .sorted { Self.active.firstIndex(of: $0.c.status)! < Self.active.firstIndex(of: $1.c.status)! }
        let past = (items ?? []).filter { !Self.active.contains($0.c.status) }
        let allNetwork = !current.isEmpty && current.allSatisfy { $0.c.track == .network }
        let step: Int = [CaseStatus.focus: 0, .delivering: 2, .resolved: 3][current.first?.c.status ?? .submitted] ?? -1

        Page(title: "ضماناتي") {
            if failed && items != nil { Notice(kind: app.isOnline ? .error : .offline, text: "ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.") }
            if items == nil && !failed {
                VStack(spacing: 12) { Skeleton(height: 190, radius: Radius.card); Skeleton(height: 76); Skeleton(height: 76) }
                    .accessibilityElement().accessibilityLabel("نحمّل ضماناتك")
            } else if items == nil {
                EmptyStateCard(heading: "لم تصلنا الصفحة",
                               message: app.isOnline ? "الخلل عندنا لا عندك. كل ما أكّدته محفوظ كما هو." : "حين يعود الاتصال نفتحها لك.",
                               actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            }
            ForEach(Array(current.enumerated()), id: \.element.id) { i, g in
                GuaranteeBlock(g: g, members: g.c.membersCount) { await load() }.riseIn(i)
            }
            if items != nil && current.isEmpty {
                EmptyStateCard(heading: past.isEmpty ? "لم تضمن حالة بعد" : "لا حالة بين يديك الآن",
                               message: "تعرف أهل حالة محتاجة؟ اطرحها، وتكون أنت ضامنها.", actionTitle: "اطرح حالة") { app.composingCase = true }
            }
            if items != nil {
                RoleSteps(current: step, network: allNetwork)
                if !allNetwork { BankCard(account: bank) }
                if !past.isEmpty { PastCases(cases: past.map(\.c)) }
            }
        }
        .onAppear { Task { await load() } }   // re-runs when coming back from a report
        .refreshable { await load() }
    }

    private func load() async {
        do { items = try await app.services.guarantor.guarantees(); failed = false } catch { failed = true }
        bank = .some(try? await app.services.guarantor.bankAccount())
    }
}

/// Status chip (`wu` / `yu`).
func guaranteeChip(_ c: CaseItem) -> (String, ChipTone) {
    if c.track == .network && c.status == .approved { return ("على لوحة الشبكة", .tint) }
    switch c.status {
    case .submitted: return ("وصلت للجنة", .quiet)
    case .underReview: return ("تراجعها اللجنة", .quiet)
    case .approved: return ("في الطابور", .tint)
    case .focus: return ("حالة التركيز", .solid)
    case .delivering: return ("اكتمل الجمع", .gold)
    case .resolved: return ("سُلّمت · موثّقة", .tint)
    case .closed: return ("مكتملة", .gold)
    case .rejected: return ("لم تُقبل", .quiet)
    }
}

/// Case block (`Au`).
struct GuaranteeBlock: View {
    let g: Guarantee
    let members: Int
    var onChanged: () async -> Void
    @Environment(AppState.self) private var app

    var body: some View {
        let c = g.c
        let pending = g.contributions.filter { $0.status == .recorded && $0.viewerCanConfirm }.count
        let showsProgress = c.status == .focus || (c.status == .approved && !g.contributions.isEmpty)
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: c.status == .delivering || c.status == .resolved ? 20 : 16) {
                chips(c)
                if c.status == .delivering || c.status == .resolved {
                    VStack(spacing: 20) {
                        if c.track != .network { Seal(size: 150, filled: 7, grow: true, label: "السنبلة مكتملة: 7 من 7 حبّات") }
                        VStack(spacing: 8) {
                            title(c)
                            if c.status == .delivering {
                                Text("اكتملت السنبلة: \(Fmt.money(c.confirmedAmount)) د.ل بين يديك. أوصلها لأهلها، ثم اكتب كيف.")
                                    .font(Typo.body(15)).foregroundStyle(Palette.muted)
                                if let due = c.deliveryDueAt {
                                    Text(due < .now ? "مضى الموعد. تعود المساهمات لحالاتك حين ترسل التقرير." : "يُوثَّق التسليم قبل \(Fmt.dayMonth(due)).")
                                        .font(Typo.body(13)).foregroundStyle(Palette.faint).monospacedDigit()
                                }
                            } else {
                                Text("وُثّق التسليم. بقي أن تكتب ماذا تغيّر لأهل الحالة، وبه تكتمل.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                            }
                        }
                        .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    Button(c.status == .delivering ? "اكتب تقرير التسليم" : "اكتب تقرير الأثر") {
                        app.push(c.status == .delivering ? .delivery(c.id) : .outcome(c.id))
                    }
                        .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true))
                } else {
                    if showsProgress {
                        HStack(spacing: 20) {
                            Sunbula(filled: c.grains, width: 76, grow: true)
                            VStack(alignment: .leading, spacing: 4) {
                                title(c)
                                Text("جمعنا \(Fmt.amount(c.confirmedAmount))\(c.targetAmount.map { " من \(Fmt.amount($0))" } ?? "") · ساهم \(c.contributorsCount) من \(members)")
                                    .font(Typo.body(14)).foregroundStyle(Palette.muted).monospacedDigit()
                            }
                        }
                    } else { title(c) }
                    if showsProgress && (pending > 0 || c.monthsActive != nil) {
                        HStack(spacing: 8) {
                            if pending > 0 { Chip("\(Plural.w(pending, Plural.contribution)) بانتظارك", tone: .quiet) }
                            if let m = c.monthsActive { Chip(Fmt.monthOrdinal(m), tone: .quiet) }
                        }
                    }
                }
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
            .zoomSource(c.id)
            .onTapGesture { app.push(.caseDetail(c.id)) }

            Button { app.push(.editCase(c.id)) } label: { TextLinkLabel(text: "عدّل الحالة") }.buttonStyle(.plain).frame(minHeight: 44)

            if !g.contributions.isEmpty && (c.status != .resolved || g.contributions.contains { $0.status == .recorded }) {
                ContributionsSection(rows: g.contributions, onChanged: onChanged)
            } else if c.status == .focus {
                EmptyStateCard(heading: "لا شيء ينتظرك", message: "نخبرك حين تصل مساهمة جديدة لهذه الحالة.")
            }
            if c.track == .network && c.status == .approved { OffersSection(offers: g.offers) { app.push(.delivery(c.id)) } }
        }
    }

    private func chips(_ c: CaseItem) -> some View {
        let s = guaranteeChip(c)
        return HStack(spacing: 8) {
            Chip(s.0, tone: s.1)
            if c.isEmergency { Chip("فكّ رقبة", tone: .lock) }
            Chip(c.category.label)
        }
    }
    private func title(_ c: CaseItem) -> some View {
        Text(c.title).font(Typo.display(22)).foregroundStyle(Palette.ink).lineLimit(3)
    }
}

/// Contributions (`Ou`).
struct ContributionsSection: View {
    let rows: [GuarantorContribution]
    var onChanged: () async -> Void
    @State private var showAllConfirmed = false
    @State private var askAll = false
    @Environment(AppState.self) private var app

    var body: some View {
        let recorded = rows.filter { $0.status == .recorded }
        let openRows = recorded.filter(\.viewerCanConfirm)
        let confirmedCount = rows.count - recorded.count
        let sorted = rows.sorted { ($0.status == .recorded ? 0 : 1, $1.createdAt) < ($1.status == .recorded ? 0 : 1, $0.createdAt) }
        var shownConfirmed = 0
        let visible = sorted.filter { r in
            if r.status == .recorded || showAllConfirmed { return true }
            shownConfirmed += 1; return shownConfirmed <= 3
        }
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(recorded.isEmpty ? "المساهمات" : "بانتظار تأكيدك").font(Typo.display(17)).foregroundStyle(Palette.emph)
                    Text(recorded.isEmpty ? Plural.w(rows.count, Plural.contribution) : "\(openRows.count) من \(rows.count)")
                        .font(Typo.body(14)).foregroundStyle(Palette.faint).monospacedDigit()
                }
                Spacer()
                if openRows.count > 1 {
                    Button("أكّد الكل") { askAll = true }.font(Typo.body(15, .semibold)).foregroundStyle(Palette.accent)
                }
            }
            .frame(minHeight: 44)
            if recorded.isEmpty { Text("لا شيء ينتظرك. كل ما وصلك أكّدته.").font(Typo.body(15)).foregroundStyle(Palette.muted) }
            VStack(spacing: 8) {
                ForEach(visible) { r in
                    ConfirmRow(row: r, confirmedLabel: r.confirmer == .committee ? "أكّدتها اللجنة" : "أكّدتها",
                               note: "مساهمتك أنت — \(r.confirmer.countsWhen).", onChanged: onChanged)
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .animation(Motion.spring, value: showAllConfirmed)
            if !showAllConfirmed && confirmedCount > 3 {
                Button { showAllConfirmed = true } label: { TextLinkLabel(text: "أظهر كل ما أُكّد (\(confirmedCount))") }.buttonStyle(.plain)
            }
            LockNote("الأسماء والمبالغ هنا لتطابق ما وصلك. تراها اللجنة والمدقّق والإدارة للتحقّق فقط، ولا تظهر في السجل.")
        }
    }
}

/// Small lock-prefixed footnote (13 faint, icon `Ia`).
struct LockNote: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Icon("lock", size: 14).foregroundStyle(Palette.faint).padding(.top, 4)
            Text(text).font(Typo.body(13)).foregroundStyle(Palette.faint)
        }
    }
}

/// Contribution row (`Jl`): open → «أكّد الاستلام» / «وصلني مبلغ آخر», confirmed, blocked.
struct ConfirmRow: View {
    let row: GuarantorContribution
    var confirmedLabel = "أكّدتها"
    var note: String? = nil
    var showsCase = false
    var onChanged: () async -> Void
    @Environment(AppState.self) private var app
    @State private var done = false
    @State private var busy = false
    @State private var failed = false
    @State private var askAmount = false
    @State private var otherAmount = ""
    @State private var haptic = 0

    private var state: String { (row.status == .confirmed || done) ? "confirmed" : row.viewerCanConfirm ? "open" : "blocked" }

    var body: some View {
        let inKind = row.method == .inKind
        let differs = state == "confirmed" && row.confirmedAmount != nil && row.amount != nil && row.confirmedAmount != row.amount
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 14) {
                Icon(row.method.icon, size: 20).foregroundStyle(Palette.accent)
                    .frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: Radius.button, style: .continuous).fill(Palette.chip))
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: "\(row.name) · \(row.method.label)\(inKind ? " — \(row.items.joined(separator: "، "))" : "")")
                        .font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                    if showsCase { Text(row.caseTitle).font(Typo.body(14)).foregroundStyle(Palette.muted).lineLimit(2) }
                    Text(Fmt.relative(row.createdAt) + (row.referenceCode.map { " · \($0)" } ?? ""))
                        .font(Typo.body(13)).foregroundStyle(Palette.faint).monospacedDigit()
                }
                Spacer(minLength: 0)
                if !inKind, let a = row.amount {
                    Text("\(Fmt.money(differs ? row.confirmedAmount! : a)) د.ل").font(Typo.figure(17, .medium)).foregroundStyle(Palette.ink)
                }
            }
            if state == "confirmed" {
                HStack(spacing: 6) { Icon("check", size: 16); Text(confirmedLabel) }
                    .font(Typo.body(14, .semibold)).foregroundStyle(Palette.accent)
                    .transition(.scale(scale: 0.8, anchor: .leading).combined(with: .opacity))
            } else if state == "open" {
                HStack(spacing: 8) {
                    Button { Task { await confirm(nil) } } label: {
                        HStack(spacing: 6) { if failed { Icon("refresh", size: 16) }; Text(failed ? "أعد المحاولة" : "أكّد الاستلام") }
                    }
                    .buttonStyle(InfaqButtonStyle(variant: failed ? .secondary : .primary, size: .md, loading: busy))
                    .accessibilityLabel("أكّد استلام مساهمة \(row.name)")
                    if !inKind {
                        Button("وصلني مبلغ آخر") { askAmount = true }.font(Typo.body(14, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                    }
                }
            }
            if differs, let a = row.amount { Text("سُجّلت \(Fmt.money(a)) د.ل، والمحتسب ما وصل.").font(Typo.body(13)).foregroundStyle(Palette.faint) }
            if state == "blocked", let note { Text(note).font(Typo.body(14)).foregroundStyle(Palette.muted) }
            if failed {
                Text("ما قدرنا نحفظ التأكيد — جرّب مرة ثانية.").font(Typo.body(14)).foregroundStyle(Palette.clayInk)
                    .padding(.horizontal, 14).padding(.vertical, 10).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.clayWash))
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.paper))
        .opacity(state == "confirmed" ? 0.8 : 1)
        .animation(Motion.bouncy, value: state)
        .sensoryFeedback(.success, trigger: haptic)
        .alert("وصلك مبلغ مختلف؟", isPresented: $askAmount) {
            TextField("المبلغ الذي وصلك", text: $otherAmount).keyboardType(.decimalPad)
            Button("أكّد الاستلام") { Task { await confirm(Double(Fmt.westernDigits(otherAmount))) } }
            Button("رجوع", role: .cancel) {}
        } message: {
            Text("سجّل \(row.name) مبلغ \(Fmt.money(row.amount ?? 0)) د.ل. اكتب ما وصلك فعلًا، فهو الذي يُحتسب للحالة.")
        }
    }

    private func confirm(_ amount: Double?) async {
        busy = true; defer { busy = false }
        do {
            try await app.services.guarantor.confirm(contributionId: row.id, amount: amount)
            failed = false; done = true; haptic += 1
            await onChanged()
        } catch { failed = true }
    }
}

/// Offers (`ku`) for a network case.
struct OffersSection: View {
    let offers: [Offer]
    var onResolved: () -> Void = {}
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "من يقدر يعاون", note: offers.isEmpty ? nil : Plural.w(offers.count, Plural.offer))
            if offers.isEmpty {
                Text("لا عروض بعد. نخبرك حين يقدر أحد يعاون.").font(Typo.body(15)).foregroundStyle(Palette.muted)
            } else {
                VStack(spacing: 8) {
                    ForEach(offers) { o in
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 0) {
                                    Text(o.name).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                                    Text(Fmt.relative(o.createdAt)).font(Typo.body(13)).foregroundStyle(Palette.faint)
                                }
                                Spacer()
                                if let phone = o.phone, let url = URL(string: "https://wa.me/\(phone.filter(\.isNumber))") {
                                    Link(destination: url) { HStack(spacing: 6) { Icon("phone", size: 16); Text("تواصل") } }
                                        .buttonStyle(InfaqButtonStyle(variant: .secondary, size: .md))
                                        .accessibilityLabel("تواصل مع \(o.name) على واتساب")
                                }
                            }
                            Text(o.text).font(Typo.body(15)).foregroundStyle(Palette.muted)
                        }
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.paper))
                        .overlay(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).strokeBorder(Palette.rule, lineWidth: 1))
                    }
                }
            }
            LockNote("العروض تصلك وحدك. أنت من يربط بينهم وبين أهل الحالة، إن رأيت ذلك مناسبًا.")
            HStack(spacing: 16) {
                Button("وصلت المعرفة لأهلها", action: onResolved).buttonStyle(InfaqButtonStyle(variant: .secondary))
                Text("حين تُقضى الحاجة، اكتب كيف.").font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
        }
    }
}

/// «دورك كضامن» (`Nu`).
struct RoleSteps: View {
    let current: Int
    let network: Bool
    private static let financial = [("أكّد المساهمات", "كل ما يصلك، يومًا بيوم"), ("اكتمل الجمع", "وحده، حين يبلغ المؤكَّد المطلوب"),
                                    ("تقرير التسليم", "خلال 14 يومًا من الاكتمال"), ("تقرير الأثر", "ماذا تغيّر لأهل الحالة")]
    private static let net = [("اقرأ العروض", "تصلك وحدك، وأنت تختار من يناسب"), ("اربط بينهم", "برضا أهل الحالة"),
                              ("تقرير التسليم", "حين تُقضى الحاجة"), ("تقرير الأثر", "ماذا تغيّر لأهل الحالة")]
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("دورك كضامن").font(Typo.display(19)).foregroundStyle(Palette.emph)
            ForEach(Array((network ? Self.net : Self.financial).enumerated()), id: \.offset) { i, s in
                let on = i == current
                HStack(spacing: 12) {
                    Text("\(i + 1)").font(Typo.body(14, on ? .semibold : .regular)).foregroundStyle(on ? Palette.accent : Palette.muted)
                        .frame(width: 28, height: 28)
                        .overlay(Circle().strokeBorder(on ? Palette.accent : Palette.edge, lineWidth: on ? 2 : 1))
                    VStack(alignment: .leading, spacing: 0) {
                        Text(s.0).font(Typo.body(15, on ? .semibold : .regular)).foregroundStyle(on ? Palette.ink : Palette.muted)
                        Text(s.1).font(Typo.body(13)).foregroundStyle(Palette.faint)
                    }
                }
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}

/// «حسابك المصرفي» (`vu`) — read view. (Editing form arrives with the guarantor flows.)
struct BankCard: View {
    let account: BankAccount??
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("حسابك المصرفي").font(Typo.display(19)).foregroundStyle(Palette.emph)
                Spacer()
                Button("غيّره") {}.font(Typo.body(15, .semibold)).foregroundStyle(Palette.accent).accessibilityLabel("غيّر حسابك المصرفي")
            }
            switch account {
            case .none:
                VStack(spacing: 12) { Skeleton(height: 44, radius: Radius.field); Skeleton(height: 44, radius: Radius.field) }
                    .accessibilityElement().accessibilityLabel("نفتح بيانات حسابك")
            case .some(.none):
                Text("بدونه لا يستطيع الأعضاء المساهمة بتحويل مصرفي.").font(Typo.body(15)).foregroundStyle(Palette.muted)
            case .some(.some(let a)):
                VStack(alignment: .leading, spacing: 12) {
                    field("المصرف", a.bankName)
                    field("صاحب الحساب", a.holderName)
                    field("رقم الحساب", a.accountNumber, mono: true)
                    if let iban = a.iban { field("الآيبان", iban, mono: true) }
                }
            }
            LockNote("يُحفظ مشفّرًا، ويظهر للأعضاء حين تكون حالتك مفتوحة للمساهمة.")
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
    private func field(_ k: String, _ v: String, mono: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(k).font(Typo.body(13)).foregroundStyle(Palette.faint)
            Text(v).font(mono ? Typo.figure(16) : Typo.body(16)).foregroundStyle(Palette.ink).textSelection(.enabled)
                .environment(\.layoutDirection, mono ? .leftToRight : .rightToLeft)
        }
    }
}

/// «حالات ضمنتها سابقًا».
struct PastCases: View {
    let cases: [CaseItem]
    @Environment(AppState.self) private var app
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("حالات ضمنتها سابقًا").font(Typo.display(19)).foregroundStyle(Palette.emph)
            ForEach(cases) { c in
                Button { app.push(.caseDetail(c.id)) } label: {
                    HStack {
                        Text(c.title).font(Typo.body(15)).foregroundStyle(Palette.ink).lineLimit(2)
                        Spacer()
                        let s = guaranteeChip(c); Chip(s.0, tone: s.1)
                    }
                    .frame(minHeight: 44)
                }
                .buttonStyle(PressScale(scale: 0.99))
            }
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}
