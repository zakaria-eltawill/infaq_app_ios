import SwiftUI

/// `/committee/cases/:id` «مراجعة حالة» (`ou`) — SCREENS.md §25.
/// Not yet ported: emergency flag/approve, demote-focus, publish/transition writes, change history (`Dc`).
struct CommitteeCaseView: View {
    let id: String
    @Environment(AppState.self) private var app
    @State private var data: CommitteeCase?
    @State private var focus: CaseItem?
    @State private var failed: ServiceError?

    var body: some View {
        Page(title: "مراجعة حالة", note: "كل ما تراه أمانة عندك.") {
            if let d = data {
                HStack {
                    Button {} label: { TextLinkLabel(text: "سجل التعديلات") }.buttonStyle(.plain)
                    Spacer()
                    Text(arrived(d.c.createdAt)).font(Typo.body(12)).foregroundStyle(Palette.chipInk)
                        .padding(.horizontal, 12).padding(.vertical, 6).background(Capsule().fill(Palette.chip))
                }
                Hero(d: d).riseIn(0)
                actionCard(d).riseIn(1)
                if [.submitted, .underReview, .approved].contains(d.c.status) {
                    ScoreSheet(d: d) { await load() }.riseIn(2)
                }
            } else if let failed {
                failed.status == 404
                ? EmptyStateCard(heading: "هذه الحالة ليست هنا", message: "ربما تغيّر حالها، أو أن الرابط غير كامل.", actionTitle: "إلى الحالات") { app.pop() }
                : EmptyStateCard(heading: "لم تصلنا الحالة", message: "تأكّد من اتصالك، ثم جرّب مرة ثانية.", actionTitle: "جرّب مرة ثانية") { Task { await load() } }
            } else {
                Skeleton(height: 160, radius: Radius.hero); Skeleton(height: 96, radius: Radius.card)
            }
        }
        .task { await load() }
    }

    private func load() async {
        failed = nil
        do {
            let d = try await app.services.committee.committeeCase(id: id)
            withAnimation(Motion.spring) { data = d }
            focus = try? await app.services.cases.focus()
        } catch { failed = (error as? ServiceError) ?? ServiceError() }
    }

    /// `iu`
    private func arrived(_ d: Date) -> String {
        let n = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: d), to: Calendar.current.startOfDay(for: .now)).day ?? 0
        return n <= 0 ? "وصلت اليوم" : n == 1 ? "وصلت أمس" : "وصلت منذ \(n) يومًا"
    }

    @ViewBuilder private func actionCard(_ d: CommitteeCase) -> some View {
        let c = d.c
        if d.scoredAt != nil && c.status == .underReview && !d.viewerIsGuarantor {
            DecisionCard(caseId: c.id) { await load() }
        } else if c.status == .approved && c.track == .network {
            Text("هذه الحالة على لوحة الشبكة: تصل العروض لضامنها وحده، ولا تدخل الطابور ولا تُنشر حالةَ تركيز.")
                .font(Typo.body(15)).foregroundStyle(Palette.muted)
                .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        } else if c.status == .approved {
            VStack(alignment: .leading, spacing: 12) {
                Text("نشر كحالة تركيز").font(Typo.display(19)).foregroundStyle(Palette.emph)
                if let f = focus {
                    Text(verbatim: f.confirmedAmount > 0
                         ? "حالة التركيز الحالية «\(f.summary)» لديها مساهمات مؤكدة — محمية بقاعدة تبذير، ولا يمكن استبدالها حتى تكتمل."
                         : "حالة التركيز الحالية «\(f.summary)» بلا مساهمات مؤكدة، وهذه الحالة مرتبة أعلى منها في الطابور — يمكن إنزالها لإخلاء الخانة.")
                        .font(Typo.body(15)).foregroundStyle(Palette.muted)
                } else {
                    Text("لا توجد حالة تركيز حاليًا — يمكن نشر هذه الحالة مباشرة.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                }
                Button("انشر كحالة تركيز") {}.buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true)).disabled(focus != nil)
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        } else if c.status == .focus {
            VStack(alignment: .leading, spacing: 8) {
                Text("التسليم").font(Typo.display(19)).foregroundStyle(Palette.emph)
                if let t = c.targetAmount {
                    Text("جُمع \(Fmt.amount(c.confirmedAmount)) من \(Fmt.amount(t)) د.ل — \(Int(c.percentFunded))%").font(Typo.body(15)).foregroundStyle(Palette.ink)
                    Text("تنتقل الحالة تلقائيًا إلى التسليم حين يكتمل تمويلها بتأكيد الضامن. ثم تنشر اللجنة حالة التركيز التالية بقرار منفصل.")
                        .font(Typo.body(12)).foregroundStyle(Palette.faint)
                } else {
                    Text("حالة بلا مبلغ محدّد — تنقلها اللجنة إلى التسليم حين تكتمل احتياجاتها.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                    Button("انقل إلى التسليم") {}.buttonStyle(InfaqButtonStyle(variant: .secondary))
                }
            }
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        }
    }
}

/// Hero card: identities in full (committee only).
private struct Hero: View {
    let d: CommitteeCase
    var body: some View {
        let c = d.c
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text(d.beneficiaryName ?? c.summary).font(Typo.display(20)).foregroundStyle(Palette.ink)
                Text([d.address, c.category.label].compactMap { $0 }.joined(separator: " · ")).font(Typo.body(14)).foregroundStyle(Palette.faint)
            }
            if let t = c.targetAmount {
                VStack(alignment: .leading, spacing: 2) {
                    Text("المطلوب").font(Typo.body(12)).foregroundStyle(Palette.faint)
                    Text("\(Fmt.amount(t)) د.ل").font(Typo.display(20, .bold)).foregroundStyle(Palette.emph)
                }
                .padding(.horizontal, 20).padding(.vertical, 16).frame(minWidth: 160, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.bg))
            }
            if d.emergencyRequested && !c.isEmergency || c.isEmergency {
                Text("يطلب الضامن أن تُعامل حالةَ فكّ رقبة." + (c.criticalDate.map { " الموعد الحرج: \(Fmt.dayMonth($0))." } ?? ""))
                    .font(Typo.body(14)).foregroundStyle(Palette.clayInk)
                    .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.button, style: .continuous).fill(Palette.clayWash))
            }
            block("ما يقرؤه الأعضاء" + (c.familySize.map { " · أفراد الأسرة: \($0)" } ?? ""), c.summary, size: 15, color: Palette.ink)
            if let r = d.relation { block("صلة الضامن بأهل الحالة", r) }
            if let s = d.situation { block("وصف الحاجة", s, size: 14, labelSize: 12) }
            if !d.evidence.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("الإثباتات").font(Typo.body(13, .semibold)).foregroundStyle(Palette.faint)
                    ForEach(d.evidence, id: \.self) { e in
                        HStack(spacing: 10) {
                            Icon("method-report", size: 17).foregroundStyle(Palette.accent)
                            Text(e).font(Typo.body(14)).foregroundStyle(Palette.ink)
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Palette.bg))
                        .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous).strokeBorder(Palette.rule, lineWidth: 1))
                    }
                }
            }
            if let notes = d.deliveryNotes {
                VStack(alignment: .leading, spacing: 6) {
                    block("تقرير التسليم", notes)
                    Text(verbatim: ["سُلّمت في \(Fmt.dayMonth(d.deliveredOn ?? .now))", d.receiptNumber.map { "إيصال رقم \u{2068}\($0)\u{2069}" },
                                    c.deliveryReferenceCode.map { "\u{2068}\($0)\u{2069}" }].compactMap { $0 }.joined(separator: " · "))
                        .font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
            }
            Rectangle().fill(Palette.rule).frame(height: 1)
            HStack(spacing: 10) {
                Text(String(c.guarantorName.prefix(1))).font(Typo.display(14, .bold)).foregroundStyle(Palette.chipInk)
                    .frame(width: 36, height: 36).background(Circle().fill(Palette.chip))
                Text("الضامن: \(c.guarantorName)").font(Typo.body(14, .semibold)).foregroundStyle(Palette.ink)
                Spacer()
                d.conflictOfInterest ? Chip("تعارض مصالح", tone: .lock) : Chip("لا تعارض مصالح", tone: .quiet)
            }
        }
        .padding(24).frame(maxWidth: .infinity, alignment: .leading).card(radius: Radius.hero)
    }
    private func block(_ label: String, _ text: String, size: CGFloat = 15, labelSize: CGFloat = 13, color: Color = Palette.muted) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(Typo.body(labelSize, .semibold)).foregroundStyle(Palette.faint)
            Text(text).font(Typo.body(size)).foregroundStyle(color)
        }
    }
}

/// «قرار اللجنة» (scored + UNDER_REVIEW).
private struct DecisionCard: View {
    let caseId: String
    var onDone: () async -> Void
    @Environment(AppState.self) private var app
    @State private var reason = ""
    @State private var busy = false
    @State private var failed = false
    @State private var decided = 0
    private var valid: Bool { reason.trimmingCharacters(in: .whitespacesAndNewlines).count >= 5 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("قرار اللجنة").font(Typo.display(19)).foregroundStyle(Palette.emph)
            InfaqTextArea(label: "سجلّ القرار — المسوّغ", text: $reason,
                          placeholder: "حاجة موثّقة بتقدير مقاول، موعد حرج قبل الشتاء، وضامن معروف بلا تعارض. أولوية واضحة.", minHeight: 110)
            Text("المسوّغ إلزامي — يُحفظ في سجل قرارات اللجنة.").font(Typo.body(12)).foregroundStyle(Palette.faint)
            if failed { InlineAlert(text: "ما قدرنا نحفظ القرار — جرّب مرة ثانية.") }
            Button("اعتمد") { Task { await decide(true) } }
                .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: busy)).disabled(!valid)
            Button("أعد للضامن لاستكمال النواقص") { Task { await decide(false) } }
                .buttonStyle(InfaqButtonStyle(variant: .tertiary, fullWidth: true)).disabled(!valid)
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
        .sensoryFeedback(.success, trigger: decided)
        .animation(Motion.spring, value: failed)
    }
    private func decide(_ approve: Bool) async {
        busy = true; defer { busy = false }
        do {
            try await app.services.committee.decide(caseId: caseId, approve: approve, reason: reason)
            decided += 1; failed = false
            if approve { await onDone() } else { app.pop() }   // REJECTED → /committee
        } catch { failed = true }
    }
}

/// «ورقة التقييم» — five axes 1–5 (`ru`/`nu`).
private struct ScoreSheet: View {
    let d: CommitteeCase
    var onSaved: () async -> Void
    @Environment(AppState.self) private var app
    @State private var axes = ScoreAxes()
    @State private var busy = false
    @State private var error: String?
    @State private var saved = 0

    private static let rows: [(WritableKeyPath<ScoreAxes, Int>, String, String)] = [
        (\.severity, "شدّة الحاجة", "الأثر إن لم تُحلّ الحالة — سجن، مرض مهمل، تشرّد = 5"),
        (\.urgency, "الاستعجال", "موعد صارم خلال أيام = 5"),
        (\.completability, "إمكانية الإتمام", "كلما اقتربت الدائرة من إغلاق الحالة كاملة، ارتفع التقييم"),
        (\.alternatives, "غياب البدائل", "لا مصدر مساعدة واقعي آخر = 5"),
        (\.empowerment, "التمكين", "مساعدة تُنهي الحاجة أعلى من مساعدة تُؤجّلها فقط"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text("ورقة التقييم").font(Typo.display(16)).foregroundStyle(Palette.emph)
                Chip("للجنة فقط", tone: .solid)
            }
            VStack(spacing: 0) {
                ForEach(Array(Self.rows.enumerated()), id: \.offset) { i, r in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(r.1).font(Typo.body(14, .semibold)).foregroundStyle(Palette.ink)
                            Spacer()
                            Text("\(axes[keyPath: r.0])").font(Typo.display(16, .bold)).foregroundStyle(Palette.emph)
                                .contentTransition(.numericText(value: Double(axes[keyPath: r.0])))
                        }
                        HStack(spacing: 6) {
                            ForEach(1...5, id: \.self) { v in
                                let on = axes[keyPath: r.0] == v
                                Button { withAnimation(Motion.bouncy) { axes[keyPath: r.0] = v } } label: {
                                    Text("\(v)").font(Typo.body(12, .semibold))
                                        .foregroundStyle(on ? Palette.onSolid : Palette.muted)
                                        .frame(maxWidth: .infinity, minHeight: 44)
                                        .background(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).fill(on ? Palette.solid : Palette.paper))
                                        .overlay(RoundedRectangle(cornerRadius: Radius.field, style: .continuous).strokeBorder(on ? .clear : Palette.edge, lineWidth: 1.5))
                                        .scaleEffect(on ? 1.04 : 1)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Text(verbatim: "\(r.1): \(v)"))
                                .accessibilityAddTraits(on ? .isSelected : [])
                            }
                        }
                        Text(r.2).font(Typo.body(12)).foregroundStyle(Palette.faint)
                    }
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { if i < 4 { Rectangle().fill(Palette.rule).frame(height: 1) } }
                }
                HStack {
                    Text("متوسّطك").font(Typo.body(14, .semibold)).foregroundStyle(Palette.muted)
                    Spacer()
                    Text(String(format: "%.1f", axes.average)).font(Typo.display(24, .bold)).foregroundStyle(Palette.emph)
                        .contentTransition(.numericText(value: axes.average))
                }
                .padding(.vertical, 12)
            }
            .padding(.horizontal, 20).padding(.vertical, 8).card()
            .sensoryFeedback(.selection, trigger: axes)

            if d.viewerIsGuarantor {
                Text("مُستبعَد — ضامن الحالة").font(Typo.body(14)).foregroundStyle(Palette.muted)
                    .padding(16).frame(maxWidth: .infinity).background(Palette.ayahBg)
            } else {
                if let error { Text(error).font(Typo.body(12)).foregroundStyle(Palette.clayInk) }
                Button("اعتمد التقييم") { Task { await save() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: busy))
            }
            if let at = d.scoredAt, let s = d.c.effectiveScore {
                Text(verbatim: "آخر تقييم — \(MeView.iso(at)) · المتوسط المسجَّل \(String(format: "%.1f", s))")
                    .font(Typo.body(12)).foregroundStyle(Palette.faint)
            }
        }
        .sensoryFeedback(.success, trigger: saved)
    }

    private func save() async {
        busy = true; defer { busy = false }
        do {
            try await app.services.committee.score(caseId: d.c.id, axes: axes)
            error = nil; saved += 1
            await onSaved()
        } catch let e as ServiceError where e.status == 409 {
            error = "عدّل الضامن الحالة بعد أن فتحتها. هذا نصّها الجديد: اقرأه، ثم قرّر."
        } catch {
            self.error = "ما قدرنا نحفظ التقييم — قد تكون أنت ضامن هذه الحالة."
        }
    }
}
