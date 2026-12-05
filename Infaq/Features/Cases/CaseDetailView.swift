import SwiftUI

/// `/cases/:id` (`al`) — SCREENS.md §14.
struct CaseDetailView: View {
    let id: String
    @Environment(AppState.self) private var app
    @State private var c: CaseItem?
    @State private var failed: ServiceError?
    @State private var contributing: CaseItem?
    /// Guarantor only: an edit waits for the committee.
    @State private var editPending = false

    var body: some View {
        Page(title: c.map(Self.meta).map(\.title) ?? "الحالة", note: c.flatMap { $0.status == .approved ? $0.queuePosition.map(Fmt.queueOrdinal) : nil }) {
            if let c { content(c) }
            else if let failed {
                failed.status == 404
                ? EmptyStateCard(heading: "هذه الحالة ليست هنا", message: "ربما تغيّر حالها، أو أن الرابط غير كامل.", actionTitle: "إلى الحالات") { app.select(.cases) }
                : EmptyStateCard(heading: "لم تصلنا الحالة", message: "تأكّد من اتصالك، ثم جرّب مرة ثانية.", actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            } else {
                Skeleton(height: 32, width: 128, radius: 999); Skeleton(height: 320, radius: Radius.card); Skeleton(height: 78, radius: Radius.card)
            }
        }
        // Primary action floats above content on the glass layer (HIG); appears with a spring once loaded.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if let c, c.status == .focus {
                Button("سجّل مساهمتك") { contributing = c }
                    .buttonStyle(FloatingActionStyle())
                    .padding(.horizontal, 20).padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(Motion.bouncy, value: c?.id)
        .sheet(item: $contributing) { c in ContributionSheet(c: c).environment(app) }
        .task { await load() }
        .onAppear {   // back from the editor: the pending-edit note may have changed
            guard let c, c.guarantorUsername == app.user?.username else { return }
            Task { editPending = (try? await app.services.cases.content(caseId: id))?.pending != nil }
        }
    }

    private func load() async {
        failed = nil
        do { c = try await app.services.cases.caseDetail(id: id) } catch { failed = (error as? ServiceError) ?? ServiceError() }
        if let c, c.guarantorUsername == app.user?.username {
            editPending = (try? await app.services.cases.content(caseId: id))?.pending != nil
        }
    }

    struct Meta { let title: String; let chip: String; let tone: ChipTone; let next: String? }
    static func meta(_ c: CaseItem) -> Meta {
        switch c.status {
        case .submitted, .underReview: Meta(title: "عند اللجنة", chip: "تراجعها اللجنة", tone: .quiet, next: "نخبر الضامن بالقرار حين يصدر.")
        case .rejected: Meta(title: "قرار اللجنة", chip: "لم تُقبل", tone: .quiet, next: nil)
        case .approved where c.track == .network: Meta(title: "على لوحة الشبكة", chip: c.category.networkLabel ?? "حالة شبكة", tone: .tint, next: "العروض تصل للضامن وحده.")
        case .approved: Meta(title: "حالة في الطابور", chip: c.queuePosition.map { "في الطابور — \(Fmt.queueOrdinal($0))" } ?? "في الطابور", tone: .tint, next: "تُفتح للجمع حين تكتمل حالة التركيز.")
        case .focus: Meta(title: c.isEmergency ? "فكّ رقبة" : "حالة التركيز", chip: c.isEmergency ? "فكّ رقبة" : "حالة التركيز", tone: c.isEmergency ? .lock : .solid, next: nil)
        case .delivering: Meta(title: "اكتمل الجمع", chip: "اكتمل الجمع", tone: .gold, next: c.deliveryDueAt.map { "يُوثَّق التسليم قبل \(Fmt.dayMonth($0))." })
        case .resolved: Meta(title: "سُلّمت الأمانة", chip: "سُلّمت · موثّقة", tone: .tint, next: "بقي تقرير الأثر، وبه تكتمل.")
        case .closed: Meta(title: "حالة مكتملة", chip: "مكتملة", tone: .gold, next: nil)
        }
    }

    @ViewBuilder private func content(_ c: CaseItem) -> some View {
        let m = Self.meta(c)
        let isMine = c.guarantorUsername == app.user?.username
        HStack(spacing: 8) {
            Chip(m.chip, tone: m.tone)
            if !(c.track == .network && m.chip == c.category.networkLabel) { Chip(c.category.label, tone: .quiet) }
            if c.isEmergency && c.status != .focus { Chip("فكّ رقبة", tone: .lock) }
        }
        Text(c.title).font(Typo.display(28)).foregroundStyle(Palette.emph).lineSpacing(28 * 0.25)
        if c.track != .network && c.status != .rejected {
            VStack(spacing: 12) {
                let full = [.delivering, .resolved, .closed].contains(c.status)
                Seal(size: 180, filled: c.status == .focus ? c.grains : full ? 7 : 0, grow: true)
                Text(c.status == .focus ? Fmt.grains(c.grains) : full ? "اكتملت السنبلة" : "تبدأ حين يحين دورها")
                    .font(Typo.body(14)).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity)
        }
        if let body = c.body { Text(body).font(Typo.body(16)).foregroundStyle(Palette.muted) }
        facts(c)
        if c.status == .closed {
            SectionTitle(title: "ماذا تغيّر؟")
            VStack(alignment: .leading, spacing: 14) {
                Text(c.outcomeStory ?? "وصلت الأمانة لأهلها. تراجع اللجنة قصتها قبل نشرها هنا.")
                    .font(Typo.body(17)).foregroundStyle(c.outcomeStory == nil ? Palette.faint : Palette.ink)
                if let ref = c.deliveryReferenceCode { Text("مرجع الإثبات: \(ref)").font(Typo.body(13)).foregroundStyle(Palette.faint) }
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        }
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Text(String(c.guarantorName.prefix(1))).font(Typo.display(18)).foregroundStyle(Palette.chipInk)
                    .frame(width: 42, height: 42).background(Circle().fill(Palette.chip))
                VStack(alignment: .leading, spacing: 2) {
                    Text(isMine ? "أنت ضامن هذه الحالة" : "الضامن: \(c.guarantorName)").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                    Text(isMine ? "تعرف أهلها وتوصلها بيدك" : "يعرف أهل الحالة ويوصلها بيده").font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
                Spacer(minLength: 0)
                if isMine && c.status != .rejected { Button("عدّل الحالة") { app.push(.editCase(c.id)) }.buttonStyle(InfaqButtonStyle(variant: .secondary)).accessibilityIdentifier("case.edit") }
            }
            if let next = m.next { Text(next).font(Typo.body(14)).foregroundStyle(Palette.muted) }
            if editPending {
                Text("لك تعديل عند اللجنة. تراه أنت وهي فقط، ويبقى هذا النص حتى توافق.").font(Typo.body(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .contain).accessibilityLabel("الضامن")
        if c.status != .rejected { WhereCard(c: c) }
        HStack(alignment: .top, spacing: 10) {
            Icon("lock", size: 16).foregroundStyle(Palette.muted)
            Text("ما تراه وصف بلا أسماء. هوية أهل الحالة عند اللجنة والضامن فقط.").font(Typo.body(14)).foregroundStyle(Palette.muted)
        }
        .padding(.horizontal, 20).padding(.vertical, 18).frame(maxWidth: .infinity, alignment: .leading).card()
    }

    @ViewBuilder private func facts(_ c: CaseItem) -> some View {
        var f: [(String, String)] = []
        let _ = {
            if let t = c.targetAmount, ![.delivering, .closed].contains(c.status) { f.append(("المطلوب", "\(Fmt.amount(t)) د.ل")) }
            if c.status == .focus {
                f.append(("جمعنا", "\(Fmt.amount(c.confirmedAmount.rounded(.down))) د.ل"))
                f.append(("ساهم", c.contributorsCount == 0 ? "لا أحد بعد" : Plural.w(c.contributorsCount, Plural.member)))
            }
            if c.status == .approved, let s = c.effectiveScore { f.append(("تقييم اللجنة", String(format: "%.1f", s))) }
            if c.status == .closed {
                if let d = c.closedAt { f.append(("اكتملت في", Fmt.month(DoneCard.ym(d)))) }
                if let m = c.monthsActive { f.append(("المدّة", Plural.w(m, Plural.month))) }
                f.append(("ساهم", Plural.w(c.contributorsCount, Plural.member)))
            }
        }()
        if !f.isEmpty {
            HStack(alignment: .top, spacing: 28) {
                ForEach(f, id: \.0) { k, v in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(k).font(Typo.body(13)).foregroundStyle(Palette.faint)
                        Text(v).font(Typo.figure(18, .medium)).foregroundStyle(Palette.ink)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }
}

/// «أين وصلت؟» vertical journey (`tl`).
struct WhereCard: View {
    let c: CaseItem
    var body: some View {
        let (labels, current) = Self.steps(c)
        VStack(alignment: .leading, spacing: 10) {
            Text("أين وصلت؟").font(Typo.display(20)).foregroundStyle(Palette.emph)
            VStack(alignment: .leading, spacing: 2) {
                ForEach(Array(labels.enumerated()), id: \.offset) { i, l in
                    let n = i + 1
                    HStack(spacing: 12) {
                        ZStack {
                            if n < current || current > labels.count { Circle().fill(Palette.solid); Icon("check", size: 12).foregroundStyle(Palette.onSolid) }
                            else if n == current { Circle().strokeBorder(Palette.accent, lineWidth: 2); Circle().fill(Palette.accent).frame(width: 8, height: 8) }
                            else { Circle().strokeBorder(Palette.edge, lineWidth: 1.5) }
                        }
                        .frame(width: 22, height: 22)
                        Text(l).font(Typo.body(15, n == current ? .semibold : .medium)).foregroundStyle(n <= current ? Palette.ink : Palette.faint)
                    }
                    .frame(minHeight: 40)
                }
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 14).frame(maxWidth: .infinity, alignment: .leading).card()
    }
    static func steps(_ c: CaseItem) -> ([String], Int) {
        if c.track == .network {
            let cur: Int = switch c.status { case .submitted, .underReview, .rejected: 1; case .approved, .focus, .delivering: 2; case .resolved: 3; case .closed: 5 }
            return (["طُرحت", "راجعتها اللجنة", "على لوحة الشبكة", "يكتب الضامن ما تغيّر"], cur)
        }
        var labels = ["طُرحت", "راجعتها اللجنة", "في الطابور", "نجمع", "يوصلها الضامن"]
        var cur: Int = switch c.status { case .submitted, .underReview, .rejected: 1; case .approved: 2; case .focus: 3; case .delivering, .resolved: 4; case .closed: 6 }
        if c.isEmergency && cur > 2 { labels.remove(at: 2); cur -= 1 }
        return (labels, cur)
    }
}
