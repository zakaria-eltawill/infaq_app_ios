import SwiftUI
import Observation

@Observable
final class HomeModel {
    var focus: CaseItem?
    var cases: [CaseItem] = []
    var mine: [MyContribution] = []
    var circle: CircleInfo?
    var loaded = false
    var failed = false

    var completed: CaseItem? { cases.filter { $0.status == .closed }.max { ($0.closedAt ?? .distantPast) < ($1.closedAt ?? .distantPast) } }
    var next: CaseItem? { cases.filter { $0.status == .approved && $0.track != .network && $0.id != focus?.id }.min { ($0.queuePosition ?? 99) < ($1.queuePosition ?? 99) } }
    var myOnFocus: [MyContribution] { mine.filter { $0.caseId == focus?.id } }

    func load(_ s: Services) async {
        failed = false
        do {
            async let f = s.cases.focus(); async let c = s.cases.cases(); async let m = s.contributions.mine(); async let ci = s.circle.circle()
            (focus, cases, mine, circle) = try await (f, c, m, ci)
            loaded = true
        } catch { failed = true }
    }
}

/// `/home` (`$s`) — phone order from SCREENS.md §9.
struct HomeView: View {
    @Environment(AppState.self) private var app
    @State private var model = HomeModel()
    @State private var contributing: CaseItem?

    var body: some View {
        Page {
            Text("الرئيسية").accessibilityAddTraits(.isHeader).frame(width: 0, height: 0).opacity(0)
            if model.failed && model.loaded { Notice(kind: .error, text: "ما قدرنا نحدّث الصفحة — نعرض آخر ما وصلنا.") }

            if !model.loaded && !model.failed { HomeSkeleton() }
            else if !model.loaded && model.failed {
                EmptyStateCard(heading: "لم تصلنا الصفحة", message: app.isOnline ? "الخلل عندنا لا عندك. مساهماتك محفوظة كما هي." : "حين يعود الاتصال نفتحها لك.",
                               actionTitle: "جرّب مرة ثانية") { Task { await model.load(app.services) } }
            } else if let focus = model.focus, focus.isCurrentlyFocus {
                SectionTitle(title: "حالة التركيز", note: focus.monthsActive.map { "\(Fmt.monthOrdinal($0)) لهذه الحالة" })
                FocusHero(c: focus, mine: model.myOnFocus, membersCount: model.circle?.membersCount ?? focus.membersCount) { contributing = focus }
                    .riseIn(0)
                if let body = focus.body {
                    Text(body).font(Typo.body(16)).foregroundStyle(Palette.muted).riseIn(1)
                }
                SectionTitle(title: "رحلة هذه الحالة")
                JourneyCard(current: 2).padding(.horizontal, 6).padding(.vertical, 20).frame(maxWidth: .infinity).card().riseIn(2)
            } else {
                EmptyStateCard(heading: "لا حالة تركيز بعد", message: "الدائرة تتأسس. أول حالة تصل من ضامن يعرف أهلها.", actionTitle: "اطرح حالة") { app.composingCase = true }
            }

            if model.loaded {
                if let done = model.completed { CompletedCard(c: done) }
                if model.focus != nil, let next = model.next { NextCard(c: next) }
                if model.focus != nil {
                    Button { app.composingCase = true } label: { TextLinkLabel(text: "تعرف حالة محتاجة؟ اطرح حالة") }
                        .buttonStyle(PressScale()).frame(maxWidth: .infinity)
                }
                if let circle = model.circle {
                    SectionTitle(title: "الدائرة هذا الشهر")
                    CircleCard(circle: circle).riseIn(3)
                    AyahFrame(ayah: .saba39)
                }
            }
        }
        .sheet(item: $contributing) { c in ContributionSheet(c: c).environment(app) }
        .task(id: app.reloadToken) { await model.load(app.services) }
        .refreshable { await model.load(app.services) }
    }
}

/// Focus hero (`Ks`).
struct FocusHero: View {
    let c: CaseItem
    let mine: [MyContribution]
    let membersCount: Int
    var onGive: () -> Void
    @Environment(AppState.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 8) {
                if c.isEmergency { Chip("فكّ رقبة", tone: .lock) }
                Chip(c.category.label)
            }
            Text(c.title).font(Typo.display(24)).foregroundStyle(Palette.ink).lineSpacing(24 * 0.25)
            VStack(spacing: 12) {
                Seal(size: 208, filled: c.grains, pale: mine.contains { !$0.isConfirmed }, grow: true, label: "السنبلة: \(Fmt.grains(c.grains))")
                Text(Fmt.grains(c.grains)).font(Typo.body(14)).foregroundStyle(Palette.muted).monospacedDigit()
            }
            .frame(maxWidth: .infinity)
            if let rem = c.remaining {
                VStack(alignment: .leading, spacing: 8) {
                    Text("المتبقي لتكتمل").font(Typo.body(14)).foregroundStyle(Palette.faint)
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        let s = Fmt.amount(rem)
                        Text(s).font(Typo.display(s.count > 6 ? 38 : 48, .medium)).foregroundStyle(Palette.emph).monospacedDigit()
                            .contentTransition(.numericText(value: rem))
                            .animation(Motion.spring, value: rem)
                        Text("د.ل").font(Typo.body(16, .medium)).foregroundStyle(Palette.muted)
                    }
                    VStack(spacing: 2) {
                        Rectangle().fill(Palette.emph.opacity(0.9)).frame(height: 1.5)
                        Rectangle().fill(Palette.emph.opacity(0.9)).frame(height: 1)
                    }
                    .frame(width: 200)
                }
                FactsRow(facts: [("جمعنا", Fmt.amount(c.confirmedAmount.rounded(.down))), ("المطلوب", Fmt.amount(c.targetAmount ?? 0)),
                                 ("ساهم", "\(c.contributorsCount) من \(membersCount)")])
            }
            if !mine.isEmpty { MyGrainRow(mine: mine) }
            VStack(alignment: .leading, spacing: 22) {
                Button(mine.isEmpty ? "سجّل مساهمتك" : "سجّل مساهمة أخرى", action: onGive)
                    .buttonStyle(InfaqButtonStyle(variant: .give, size: .xl, fullWidth: true))
                    .accessibilityIdentifier("home.give")
                GuarantorRow(c: c, isMine: c.guarantorUsername == app.user?.username)
            }
        }
        .padding(22)
        .card(radius: Radius.hero)
    }
}

struct FactsRow: View {
    let facts: [(String, String)]
    var body: some View {
        HStack(alignment: .top, spacing: 20) {
            ForEach(facts, id: \.0) { k, v in
                VStack(alignment: .leading, spacing: 2) {
                    Text(k).font(Typo.body(13)).foregroundStyle(Palette.faint)
                    Text(v).font(Typo.figure(17, .medium)).foregroundStyle(Palette.ink)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

/// My-grain row (`Gs`).
struct MyGrainRow: View {
    let mine: [MyContribution]
    var body: some View {
        let pending = mine.first { !$0.isConfirmed }
        HStack(spacing: 14) {
            SingleGrain(size: 16, pale: pending != nil)
            VStack(alignment: .leading, spacing: 2) {
                Text(pending != nil ? "وصلت مساهمتك" : "حبّتك في السنبلة").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                Text(pending.map { $0.confirmer.countsWhen } ?? (mine.first?.confirmer == .committee ? "أكّدتها اللجنة، بارك الله فيك." : "أكّدها الضامن، بارك الله فيك."))
                    .font(Typo.body(13)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper2))
    }
}

struct GuarantorRow: View {
    let c: CaseItem
    let isMine: Bool
    var body: some View {
        HStack(spacing: 12) {
            Text(String(c.guarantorName.prefix(1))).font(Typo.display(18)).foregroundStyle(Palette.chipInk)
                .frame(width: 42, height: 42).background(Circle().fill(Palette.chip))
            VStack(alignment: .leading, spacing: 2) {
                Text(isMine ? "أنت ضامن هذه الحالة" : "الضامن: \(c.guarantorName)").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).lineLimit(2)
                Text(isMine ? "توصلها بيدك" : "يوصلها بيده").font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            Spacer(minLength: 0)
            if !isMine, let phone = c.guarantorPhone, let url = URL(string: "https://wa.me/\(phone.filter(\.isNumber))") {
                Link(destination: url) {
                    HStack(spacing: 8) { Icon("phone", size: 18); Text("تواصل") }
                }
                .buttonStyle(InfaqButtonStyle(variant: .secondary))
                .accessibilityLabel("تواصل مع \(c.guarantorName) على واتساب")
            }
        }
    }
}

/// Horizontal journey (`ts`): «طُرحت · راجعتها اللجنة · نجمع الآن · يوصلها الضامن».
struct JourneyCard: View {
    let current: Int  // 0-based
    private let labels = ["طُرحت", "راجعتها اللجنة", "نجمع الآن", "يوصلها الضامن"]
    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(labels.enumerated()), id: \.offset) { i, label in
                VStack(spacing: 8) {
                    ZStack {
                        if i < current {
                            Circle().fill(Palette.solid)
                            Icon("check", size: 14).foregroundStyle(Palette.onSolid)
                        } else if i == current {
                            Circle().fill(Palette.chip).frame(width: 34, height: 34)
                            Circle().fill(Palette.paper)
                            Circle().strokeBorder(Palette.accent, lineWidth: 2)
                            Circle().fill(Palette.accent).frame(width: 9, height: 9)
                        } else {
                            Circle().fill(Palette.paper)
                            Circle().strokeBorder(Palette.edge, lineWidth: 1.5)
                        }
                    }
                    .frame(width: 26, height: 26)
                    Text(label).font(Typo.body(13, i == current ? .semibold : .medium))
                        .foregroundStyle(i == current ? Palette.accent : i < current ? Palette.muted : Palette.faint)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .background(alignment: .top) {
                    if i < labels.count - 1 {
                        GeometryReader { g in
                            Path { p in p.move(to: CGPoint(x: g.size.width / 2 + 17, y: 13)); p.addLine(to: CGPoint(x: g.size.width * 1.5 - 17, y: 13)) }
                                .stroke(i < current ? Palette.accent : Palette.edge, style: StrokeStyle(lineWidth: 1.5, dash: i < current ? [] : [4, 4]))
                        }
                        .environment(\.layoutDirection, .rightToLeft)
                        .flipsForRightToLeftLayoutDirection(true)
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("رحلة الحالة")
    }
}

struct CompletedCard: View {
    let c: CaseItem
    @Environment(AppState.self) private var app
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text("آخر ما اكتمل").font(Typo.body(13)).foregroundStyle(Palette.faint); Spacer(); Chip("مكتملة", tone: .gold) }
            Text(c.title).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(2)
            Button { app.push(.caseDetail(c.id)) } label: { TextLinkLabel(text: "لحظة الاكتمال", size: 14) }.buttonStyle(.plain)
        }
        .padding(.horizontal, 24).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}

struct NextCard: View {
    let c: CaseItem
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text("التالية في الطابور").font(Typo.body(13)).foregroundStyle(Palette.faint); Spacer(); Chip(c.category.label) }
            Text(c.title).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(2)
            if let t = c.targetAmount { Text("المطلوب \(Fmt.amount(t)) د.ل").font(Typo.body(14)).foregroundStyle(Palette.muted) }
        }
        .padding(.horizontal, 24).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}

/// «الدائرة هذا الشهر» (`Xs`).
struct CircleCard: View {
    let circle: CircleInfo
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(Fmt.int(circle.gaveThisMonth)).font(Typo.display(40, .medium)).foregroundStyle(Palette.emph)
                Text("من \(Plural.w(circle.membersCount, Plural.memberAcc)) ساهموا").font(Typo.body(15)).foregroundStyle(Palette.muted)
            }
            if circle.membersCount <= 30 {
                FlowDots(total: circle.membersCount, filled: circle.gaveThisMonth)
            }
            Text("الدائرة تتحرّك معًا — بلا أسماء ولا مبالغ. " + (circle.daysLeft == 0 ? "اليوم آخر أيام الدورة" : "بقي \(Plural.w(circle.daysLeft, Plural.day)) على إغلاق الدورة") + ".")
                .font(Typo.body(14)).foregroundStyle(Palette.faint)
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}

struct FlowDots: View {
    let total: Int, filled: Int
    var body: some View {
        let cols = Array(repeating: GridItem(.fixed(14), spacing: 7), count: 15)
        LazyVGrid(columns: cols, alignment: .leading, spacing: 7) {
            ForEach(0..<total, id: \.self) { i in
                Circle().fill(i < filled ? Palette.gold : .clear)
                    .overlay(Circle().strokeBorder(i < filled ? .clear : Palette.grainEmpty, lineWidth: 1.5))
                    .frame(width: 14, height: 14)
            }
        }
        .accessibilityElement().accessibilityLabel("ساهم \(filled) من \(total) عضوًا")
    }
}

struct HomeSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Skeleton(height: 28, width: 96, radius: 999)
            Skeleton(height: 32, width: 230, radius: 7)
            Skeleton(height: 208, width: 208, radius: 104).frame(maxWidth: .infinity)
            Skeleton(height: 48, width: 160, radius: 7)
            Skeleton(height: 56, radius: Radius.button)
        }
        .padding(22).card(radius: Radius.hero)
        .accessibilityElement().accessibilityLabel("نحمّل حالة التركيز")
    }
}
