import SwiftUI

enum CasesTab: Hashable { case queue, network, done }

/// Segmented tabs (`ll`): panel track p4, sliding solid indicator, 44 high.
struct SegmentedTabs<T: Hashable>: View {
    let items: [(T, String, Int?)]
    @Binding var selection: T
    @Namespace private var ns
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(items, id: \.0) { value, label, count in
                    let on = selection == value
                    Button { withAnimation(Motion.spring) { selection = value } } label: {
                        HStack(spacing: 6) {
                            Text(label).font(Typo.body(15, on ? .semibold : .medium))
                            if let count { Text(Fmt.int(count)).font(Typo.figure(13)).opacity(0.8) }
                        }
                        .foregroundStyle(on ? Palette.onSolid : Palette.muted)
                        .padding(.horizontal, 20).frame(minHeight: 44)
                        .background { if on { RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Palette.solid).matchedGeometryEffect(id: "ind", in: ns) } }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(verbatim: label))
                    .accessibilityValue(count.map { Fmt.int($0) } ?? "")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(4)
            .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.panel))
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

/// `/cases`, `/cases/network`, `/cases/done` (`El`).
struct CasesView: View {
    @Environment(AppState.self) private var app
    @State private var board: Board?
    @State private var failed = false
    @State private var offering: CaseItem?

    var body: some View {
        @Bindable var app = app
        let tab = app.casesTab
        Page {
            HStack {
                Text("الحالات").font(Typo.display(28)).foregroundStyle(Palette.emph)
                Spacer()
                if tab == .queue {
                    Button { app.composingCase = true } label: { HStack(spacing: 6) { Icon("plus", size: 18); Text("اطرح حالة") } }
                        .buttonStyle(InfaqButtonStyle(variant: .secondary))
                }
            }
            .frame(minHeight: 48)
            SegmentedTabs(items: [(CasesTab.queue, "الطابور", board.map { $0.focus.count + $0.waiting.count }),
                                  (.network, "لوحة الشبكة", board?.network.count), (.done, "المكتملة", board?.completed.count)], selection: $app.casesTab)
                .accessibilityLabel("أقسام الحالات")
            if tab == .network { Text("معرفتك قد تكون هي الصدقة.").font(Typo.body(15)).foregroundStyle(Palette.muted) }

            if let board {
                switch tab {
                case .queue: queue(board)
                case .network: network(board)
                case .done: done(board)
                }
            } else if failed {
                EmptyStateCard(heading: "لم تصلنا الحالات", message: app.isOnline ? "الخلل عندنا لا عندك." : "حين يعود الاتصال نفتحها لك.", actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            } else {
                VStack(spacing: 16) { Skeleton(height: 150, radius: Radius.card); Skeleton(height: 84); Skeleton(height: 84) }
                    .accessibilityElement().accessibilityLabel("نحمّل الحالات")
            }
        }
        .task(id: app.reloadToken) { await load() }
        .refreshable { await load() }
        .sheet(item: $offering) { c in
            NetworkOfferSheet(c: c) {
                // Optimistic: the card turns into «وصل عرضك للضامن», then the board refreshes.
                offering = nil
                withAnimation(Motion.spring) {
                    if let i = board?.network.firstIndex(where: { $0.id == c.id }) { board?.network[i].viewerOffered = true }
                }
                Task { await load() }
            }
            .environment(app)
        }
    }

    private func load() async {
        failed = false
        do { board = try await app.services.cases.board() } catch { failed = true }
    }

    @ViewBuilder private func queue(_ b: Board) -> some View {
        ForEach(b.focus) { c in
            Button { app.push(.caseDetail(c.id)) } label: { FocusRowCard(c: c).zoomSource(c.id) }.buttonStyle(PressScale(scale: 0.99))
        }
        SectionTitle(title: "في الانتظار", note: "تُفتح بالترتيب")
        if b.waiting.isEmpty {
            EmptyStateCard(heading: "لا أحد ينتظر الآن", message: "الطابور فارغ\(b.focus.isEmpty ? "" : " بعد حالة التركيز"). إن عرفتَ أهل حاجة بنفسك، كن ضامنهم.", actionTitle: "اطرح حالة") { app.composingCase = true }
        } else {
            VStack(spacing: 8) {
                ForEach(Array(b.waiting.enumerated()), id: \.element.id) { i, c in
                    Button { app.push(.caseDetail(c.id)) } label: { WaitingRow(c: c, position: c.queuePosition ?? i + 1).zoomSource(c.id) }.buttonStyle(PressScale(scale: 0.99))
                }
            }
        }
        VStack(alignment: .leading, spacing: 8) {
            Text("كيف يُرتّب الطابور؟").font(Typo.display(20)).foregroundStyle(Palette.emph)
            Text("تقييم اللجنة على خمسة محاور يحدّد الأولوية — لا أقدمية ولا واسطة. حالة «فكّ رقبة» وحدها تُقاطع الترتيب.")
                .font(Typo.body(15)).foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }

    @ViewBuilder private func network(_ b: Board) -> some View {
        if b.network.isEmpty {
            EmptyStateCard(heading: "لا أحد يطلب معرفة الآن", message: "حين يحتاج أحد عملًا أو طبيبًا أو مشورة، يظهر هنا — ومعرفتك قد تكون هي الصدقة.")
        } else {
            ForEach(b.network) { c in NetworkCard(c: c, isMine: c.guarantorUsername == app.user?.username) { offering = c } }
        }
    }

    @ViewBuilder private func done(_ b: Board) -> some View {
        if b.completed.isEmpty {
            EmptyStateCard(heading: "لم تكتمل حالة بعد", message: "حين تكتمل أول حالة، تبقى قصتها هنا بلا أسماء ولا مبالغ.")
        } else {
            ForEach(b.completed) { c in
                Button { app.push(.caseDetail(c.id)) } label: { DoneCard(c: c).zoomSource(c.id) }.buttonStyle(PressScale(scale: 0.99))
            }
        }
    }
}

struct FocusRowCard: View {
    let c: CaseItem
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                c.isEmergency ? Chip("فكّ رقبة", tone: .lock) : Chip("حالة التركيز", tone: .solid)
                Chip(c.category.label)
                Spacer()
                Text("تُجمع الآن").font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            Text(c.title).font(Typo.display(22)).foregroundStyle(Palette.ink).lineLimit(3).multilineTextAlignment(.leading)
            Text([c.remaining.map { "المتبقي \(Fmt.amount($0.rounded(.up))) د.ل" } ?? "احتياجات عينية",
                  c.monthsActive.map(Fmt.monthOrdinal), "الضامن \(c.guarantorName)"].compactMap { $0 }.joined(separator: " · "))
                .font(Typo.body(14)).foregroundStyle(Palette.muted)
            if c.targetAmount != nil { MiniSunbulaRow(filled: c.grains) }
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .overlay(alignment: .leading) {
            UnevenRoundedRectangle(topLeadingRadius: Radius.card, bottomLeadingRadius: Radius.card).fill(c.isEmergency ? Palette.clay : Palette.accent).frame(width: 4)
        }
    }
}

/// Mini row (`la`): 7 ellipses, first grain on the right.
struct MiniSunbulaRow: View {
    let filled: Double
    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<7, id: \.self) { i in
                let f = max(0, min(1, filled - Double(i)))
                ZStack {
                    Ellipse().strokeBorder(Palette.grainEmpty, lineWidth: 1.6)
                    Ellipse().fill(Palette.gold).mask(alignment: .bottom) { Rectangle().frame(height: 18 * f) }
                }
                .frame(width: 11, height: 18)
            }
        }
        .frame(width: 120, height: 22, alignment: .leading)
        .accessibilityElement().accessibilityLabel("السنبلة: \(Fmt.grains(filled))")
    }
}

struct WaitingRow: View {
    let c: CaseItem
    let position: Int
    var body: some View {
        HStack(spacing: 16) {
            Text(Fmt.int(position)).font(Typo.body(15)).foregroundStyle(Palette.ink)
                .frame(width: 36, height: 36).overlay(Circle().strokeBorder(Palette.edge, lineWidth: 1.5))
                .accessibilityLabel("الدور \(position)")
            VStack(alignment: .leading, spacing: 6) {
                Text(c.title).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(2).multilineTextAlignment(.leading)
                HStack(spacing: 8) {
                    Chip(c.category.label)
                    Text(c.targetAmount.map { "المطلوب \(Fmt.amount($0)) د.ل" } ?? "احتياجات عينية").font(Typo.body(14)).foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 0)
            if let s = c.effectiveScore {
                VStack(spacing: 0) {
                    Text(String(format: "%.1f", s)).font(Typo.figure(20, .medium)).foregroundStyle(Palette.emph)
                    Text("تقييم اللجنة").font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper))
        .overlay(RoundedRectangle(cornerRadius: Radius.row).strokeBorder(Palette.rule, lineWidth: 1))
    }
}

struct NetworkCard: View {
    let c: CaseItem
    let isMine: Bool
    var onOffer: () -> Void = {}
    @Environment(AppState.self) private var app
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Icon(c.category == .jobSeeking ? "briefcase" : c.category == .medical ? "stethoscope" : "share", size: 20)
                    .foregroundStyle(Palette.accent).frame(width: 40, height: 40)
                    .background(RoundedRectangle(cornerRadius: 11).fill(Palette.chip))
                Chip(c.category.networkLabel ?? c.category.label)
                Spacer()
                Text(Self.since(c.createdAt)).font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            Button { app.push(.caseDetail(c.id)) } label: {
                Text(c.title).font(Typo.display(22)).foregroundStyle(Palette.ink).lineLimit(3).multilineTextAlignment(.leading)
            }.buttonStyle(.plain)
            if let body = c.body { Text(body).font(Typo.body(15)).foregroundStyle(Palette.muted).lineLimit(5) }
            HStack(spacing: 12) {
                if isMine {
                    Button { app.push(.guarantor) } label: { TextLinkLabel(text: "افتحها في ضماناتي") }.buttonStyle(.plain)
                    Text("أنت ضامنها، والعروض تصلك وحدك").font(Typo.body(13)).foregroundStyle(Palette.faint)
                } else if c.viewerOffered {
                    HStack(spacing: 8) { Icon("check", size: 17); Text("وصل عرضك للضامن") }
                        .font(Typo.body(15, .semibold)).foregroundStyle(Palette.accent)
                        .transition(.scale(scale: 0.9).combined(with: .opacity))
                    Text("العرض يصل للضامن وحده").font(Typo.body(13)).foregroundStyle(Palette.faint)
                } else {
                    Button("أقدر أعاون", action: onOffer).buttonStyle(InfaqButtonStyle(variant: .primary, size: .md))
                    Text("العرض يصل للضامن وحده").font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
            }
            .frame(minHeight: 48)
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading).card()
    }
    /// `fs(days)`
    static func since(_ d: Date) -> String {
        let days = Calendar.current.dateComponents([.day], from: d, to: .now).day ?? 0
        if days < 1 { return "اليوم" }
        let f = PluralForms(one: "يوم واحد", two: "يومين", few: "أيام", many: "يومًا", other: "يوم")
        return "منذ \(Plural.w(days, f))"
    }
}

struct DoneCard: View {
    let c: CaseItem
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Sunbula(filled: 7, width: 26)
                Text(Fmt.month(Self.ym(c.closedAt ?? .now)) + (c.monthsActive.map { " · \(Plural.w($0, Plural.month))" } ?? ""))
                    .font(Typo.body(13)).foregroundStyle(Palette.faint)
                Spacer()
                Chip("مكتملة", tone: .gold)
            }
            Text(c.title).font(Typo.display(22)).foregroundStyle(Palette.ink).lineLimit(3).multilineTextAlignment(.leading)
            Text(c.outcomeStory ?? "وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.")
                .font(Typo.body(15)).foregroundStyle(c.outcomeStory == nil ? Palette.faint : Palette.muted).lineLimit(6).multilineTextAlignment(.leading)
            if let ref = c.deliveryReferenceCode {
                Text("مرجع الإثبات: \(ref)").font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
        }
        .padding(18).frame(maxWidth: .infinity, alignment: .leading).card()
    }
    static func ym(_ d: Date) -> String { let c = Calendar.current.dateComponents([.year, .month], from: d); return String(format: "%04d-%02d", c.year!, c.month!) }
}
