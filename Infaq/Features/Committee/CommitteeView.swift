import SwiftUI

/// `/committee` «مراجعة اللجنة» (`$l`) — SCREENS.md §24. COMMITTEE / ADMIN only.
struct CommitteeView: View {
    @Environment(AppState.self) private var app
    @State private var board: CommitteeBoard?
    @State private var failed = false

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 4) {
                Text("مراجعة اللجنة").font(Typo.display(24, .bold)).foregroundStyle(Palette.emph)
                Text(board.map { "\($0.pending.count) حالات بانتظار المراجعة" } ?? "")
                    .font(Typo.body(14)).foregroundStyle(Palette.faint).monospacedDigit()
                    .contentTransition(.numericText())
            }
            if let b = board {
                if !b.changes.isEmpty {
                    section("تعديلات تنتظر قراركم", "يبقى النص الذي قيّمتموه منشورًا حتى تعتمدوا الجديد.") {
                        ForEach(b.changes) { c in
                            linkRow(title: c.caseTitle,
                                    sub: [c.proposedByName, Fmt.relative(c.proposedAt), c.changedFields.map(CaseChange.label).joined(separator: "، ")].joined(separator: " · "),
                                    action: "قارنه", mine: !c.viewerCanDecide) { app.push(.committeeChange(c.caseId)) }
                        }
                    }
                }
                if !b.ownGifts.isEmpty {
                    section("مساهمات الضامنين لحالاتهم", "الضامن لا يؤكّد مساهمته بنفسه. تحقّق منها معه أو من كشف الحساب، ثم أكّدها.") {
                        ForEach(b.ownGifts) { g in
                            ConfirmRow(row: g, confirmedLabel: "أكّدتها اللجنة", showsCase: true) { await load() }
                        }
                    }
                }
                if !b.stories.isEmpty {
                    section("قصص أثر بانتظار النشر", "اقرأها قبل الدائرة: لا اسم، ولا مبلغ، ولا ما يكشف أهل الحالة.") {
                        ForEach(b.stories) { s in
                            linkRow(title: s.c.title, sub: "كتبها \(s.guarantorName) · \(Fmt.relative(s.filedAt))", action: "اقرأها", mine: isMine(s.c)) { app.push(.committeeStory(s.c.id)) }
                        }
                    }
                }
                if !b.followUps.isEmpty {
                    section("متابعة التسليم", "حالات اكتمل تمويلها ولم يصل تقرير تسليمها بعد — اطمئنّوا على الضامن برفق، بلا استعجال.", smallHeading: true) {
                        ForEach(b.followUps) { f in
                            Button { app.push(.caseDetail(f.c.id)) } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack(alignment: .center, spacing: 12) {
                                        Text(f.c.title).font(Typo.display(16)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                                        Spacer()
                                        Text("منذ \(f.daysSinceFunded <= 10 ? "\(f.daysSinceFunded) أيام" : "\(f.daysSinceFunded) يومًا")")
                                            .font(Typo.body(12)).foregroundStyle(Palette.muted)
                                    }
                                    Text("الضامن: \(f.c.guarantorName)\(f.isOverdue ? " — تجاوز 14 يومًا، والمساهمات لحالاته متوقفة حتى يُوثّق." : "")")
                                        .font(Typo.body(12)).foregroundStyle(Palette.faint).multilineTextAlignment(.leading)
                                }
                                .padding(.horizontal, 24).padding(.vertical, 16).frame(maxWidth: .infinity, alignment: .leading).card()
                                .zoomSource(f.c.id)
                            }
                            .buttonStyle(PressScale(scale: 0.99))
                        }
                    }
                }
                Text("بانتظار المراجعة").font(Typo.display(17)).foregroundStyle(Palette.emph).padding(.top, 8)
                if b.pending.isEmpty {
                    EmptyStateCard(heading: "لا حالات بانتظار المراجعة", message: "حين تصل حالة جديدة من ضامن، تظهر هنا.")
                } else {
                    VStack(spacing: 12) {
                        ForEach(Array(b.pending.enumerated()), id: \.element.id) { i, c in
                            Button { app.push(.committeeCase(c.id)) } label: { PendingCard(c: c).zoomSource(c.id) }
                                .buttonStyle(PressScale(scale: 0.99))
                                .riseIn(i)
                        }
                    }
                }
                Text("للجنة فقط — هنا وحدها تظهر الهويات كاملة. كل ما تراه أمانة عندك.")
                    .font(Typo.body(12)).foregroundStyle(Palette.chipInk).multilineTextAlignment(.center)
                    .padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: .infinity)
                    .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.chip))
            } else if failed {
                EmptyStateCard(heading: "لم تصلنا الصفحة", message: app.isOnline ? "الخلل عندنا لا عندك." : "حين يعود الاتصال نفتحها لك.",
                               actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            } else {
                VStack(spacing: 12) { Skeleton(height: 120, radius: Radius.card); Skeleton(height: 120, radius: Radius.card) }
            }
        }
        .task(id: app.reloadToken) { await load() }
        .onAppear { if board != nil { Task { await load() } } }
        .refreshable { await load() }
    }

    private func load() async {
        do { let b = try await app.services.committee.committeeBoard(); withAnimation(Motion.spring) { board = b }; failed = false }
        catch { failed = true }
    }
    private func isMine(_ c: CaseItem) -> Bool { c.guarantorUsername == app.user?.username }

    private func section<C: View>(_ title: String, _ note: String, smallHeading: Bool = false, @ViewBuilder _ content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Typo.display(smallHeading ? 16 : 17)).foregroundStyle(Palette.emph)
                Text(note).font(Typo.body(smallHeading ? 12 : 14)).foregroundStyle(smallHeading ? Palette.faint : Palette.muted)
            }
            VStack(spacing: 8) { content() }
        }
    }

    private func linkRow(title: String, sub: String?, action: String, mine: Bool, tap: @escaping () -> Void) -> some View {
        Button(action: tap) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink).lineLimit(2).multilineTextAlignment(.leading)
                    if let sub { Text(verbatim: sub).font(Typo.body(14)).foregroundStyle(Palette.faint).multilineTextAlignment(.leading) }
                }
                Spacer()
                if mine { Chip("أنت ضامنها", tone: .quiet) } else { Text(action).font(Typo.body(15, .semibold)).foregroundStyle(Palette.accent) }
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.paper))
            .overlay(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).strokeBorder(Palette.rule, lineWidth: 1))
        }
        .buttonStyle(PressScale(scale: 0.99))
        .disabled(mine)
    }
}

/// Pending-review card: full summary (display 16), arrival/status, guarantor, emergency lock.
struct PendingCard: View {
    let c: CaseItem
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 12) {
                Text(c.summary).font(Typo.display(16)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Text(c.status == .submitted ? "وصلت \(Fmt.relative(c.createdAt))" : "قيد المراجعة")
                    .font(Typo.body(12)).foregroundStyle(Palette.faint).fixedSize()
            }
            Text("الضامن: \(c.guarantorName)").font(Typo.body(12)).foregroundStyle(Palette.faint)
            if c.emergencyRequested && !c.isEmergency { Chip("يطلب فكّ رقبة", tone: .lock).padding(.top, 2) }
        }
        .padding(.horizontal, 24).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}
