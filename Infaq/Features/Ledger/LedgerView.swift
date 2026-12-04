import SwiftUI

/// `/ledger` (`Y`) — SCREENS.md §17.
struct LedgerView: View {
    @Environment(AppState.self) private var app
    @State private var months: [String] = []
    @State private var month = ""
    @State private var ledger: Ledger?
    @State private var failed = false

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 6) {
                Text("السجل").font(Typo.display(26)).foregroundStyle(Palette.emph)
                Text("أمانة كاملة للجمع، وستر كامل للأشخاص.").font(Typo.body(15)).foregroundStyle(Palette.muted)
            }
            if months.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(months, id: \.self) { m in
                            Button { month = m } label: { Chip(m == month || !m.hasPrefix(String(month.prefix(4))) ? Fmt.month(m) : String(Fmt.month(m).split(separator: " ")[0]), tone: m == month ? .solid : .quiet) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            if let l = ledger { content(l) }
            else if failed {
                EmptyStateCard(heading: "لم تصلنا الصفحة", message: app.isOnline ? "الخلل عندنا لا عندك. حركاتك محفوظة كما هي." : "حين يعود الاتصال نفتح السجل لك.", actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            } else {
                VStack(spacing: 12) {
                    Skeleton(height: 120, radius: Radius.hero)
                    ForEach(0..<4, id: \.self) { _ in Skeleton(height: 66) }
                    Text("نجمع الحركات…").font(Typo.body(14)).foregroundStyle(Palette.faint)
                }
            }
        }
        .task(id: app.reloadToken) { await bootstrap() }
        .onChange(of: month) { Task { await load() } }
    }

    private func bootstrap() async {
        do {
            months = try await app.services.circle.cycles().sorted(by: >)
            if month.isEmpty || !months.contains(month) { month = months.first ?? "" } else { await load() }
        } catch { failed = true }
    }
    private func load() async {
        failed = false; ledger = nil
        do { ledger = try await app.services.circle.ledger(month: month) } catch { failed = true }
    }

    @ViewBuilder private func content(_ l: Ledger) -> some View {
        let monthName = String(Fmt.month(l.month).split(separator: " ")[0])
        let empty = l.entries.isEmpty
        if !(empty && l.confirmedTotal == 0 && l.disbursedTotal == 0 && l.rolledOverTotal == 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    Text("دورة \(Fmt.month(l.month))").font(Typo.display(19)).foregroundStyle(Palette.spineInk)
                    Spacer()
                    Text("بالدينار الليبي").font(Typo.body(13)).foregroundStyle(Palette.spineMuted)
                }
                // Labels share one row and figures another, so the figures line up even when a label wraps.
                let totals = [("جُمع ومؤكّد", l.confirmedTotal), ("صُرف", l.disbursedTotal), ("مُرحّل للدورة القادمة", l.rolledOverTotal)]
                Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 2) {
                    GridRow(alignment: .bottom) {
                        ForEach(totals, id: \.0) { k, _ in
                            Text(k).font(Typo.body(13)).foregroundStyle(Palette.spineMuted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    GridRow {
                        ForEach(totals, id: \.0) { _, v in
                            Text(Fmt.amount(v)).font(Typo.figure(22, .medium)).foregroundStyle(Palette.spineInk)
                                .contentTransition(.numericText())
                        }
                    }
                }
            }
            .padding(.horizontal, 20).padding(.vertical, 22)
            .background(RoundedRectangle(cornerRadius: Radius.hero).fill(Palette.spine))
        }
        if empty {
            l.isOpen
            ? EmptyStateCard(heading: "الدفتر مفتوح، والصفحة بيضاء", message: "أول مساهمة في دورة \(monthName) تُسجَّل هنا — بلا اسم ولا مبلغ.", actionTitle: "اذهب لحالة التركيز") { app.select(.home) }
            : EmptyStateCard(heading: "لا حركات في هذه الدورة", message: "لم تُسجَّل فيها مساهمة ولا صرف.")
        } else {
            HStack(alignment: .top, spacing: 14) {
                Icon("eye-off", size: 19).foregroundStyle(Palette.muted)
                Text("لا أسماء ولا مبالغ فردية في هذا السجل — المبلغ الفردي لا يراه إلا صاحبه، وللتحقّق: ضامن الحالة واللجنة والمدقّق والإدارة.")
                    .font(Typo.body(14)).foregroundStyle(Palette.muted)
            }
            SectionTitle(title: "حركات الدورة", note: Plural.w(l.entries.count, Plural.movement))
            VStack(spacing: 8) { ForEach(l.entries) { e in EntryRow(e: e) } }
            VStack(alignment: .leading, spacing: 6) {
                Text("مطابقة الدورة").font(Typo.display(19)).foregroundStyle(Palette.emph)
                auditRow("وصلت كما سُجّلت", l.matched)
                auditRow("فروقات", l.mismatched)
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        }
    }
    private func auditRow(_ k: String, _ v: Int) -> some View {
        HStack { Text(k).font(Typo.body(14)).foregroundStyle(Palette.muted); Spacer(); Text(Fmt.int(v)).font(Typo.figure(15, .medium)).foregroundStyle(Palette.ink) }
            .frame(minHeight: 36)
    }
}

struct EntryRow: View {
    let e: LedgerEntry
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Icon(e.method?.icon ?? "method-report", size: 20).foregroundStyle(Palette.accent)
                .frame(width: 42, height: 42).background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.chip))
            // Chip beside the title when the title fits on one line; otherwise under the text.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) { title.fixedSize(); meta }
                    Spacer(minLength: 0)
                    chip
                }
                VStack(alignment: .leading, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) { title; meta }
                    chip
                }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper))
    }
    private var title: some View {
        Text(verbatim: "\(e.kind == .disbursement ? "صرف" : "مساهمة") · \(e.method?.label ?? "تقرير تسليم")")
            .font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
    }
    private var meta: some View {
        Text(verbatim: "\(Fmt.dayMonth(e.date)) · \(e.caseSummary)").font(Typo.body(13)).foregroundStyle(Palette.faint).lineLimit(2)
    }
    @ViewBuilder private var chip: some View {
        switch e.state {
        case .awaitingGuarantor: Chip("بانتظار الضامن", tone: .quiet).fixedSize()
        case .documented: Chip("موثّقة").fixedSize()
        case .confirmed: Chip("أكّدها الضامن").fixedSize()
        }
    }
}
