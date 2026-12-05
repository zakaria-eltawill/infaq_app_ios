import SwiftUI

/// `/committee/cases/:id/change` (`Dc`): a guarantor's edit, the old text beside the new.
/// The pending edit (if any) comes with the decision; earlier ones are collapsible below.
struct CommitteeChangeView: View {
    let id: String
    @Environment(AppState.self) private var app
    private enum Failure { case missing, error }
    @State private var changes: [CaseChange]?
    @State private var failure: Failure?
    @State private var status: String?

    private var pending: CaseChange? { changes?.first { $0.status == .pending } }
    private var past: [CaseChange] { changes?.filter { $0.status != .pending } ?? [] }

    var body: some View {
        Page(title: pending != nil ? "تعديل على حالة" : "سجل التعديلات", note: "القديم أمام الجديد.") {
            if let failure {
                EmptyStateCard(heading: failure == .missing ? "هذه الحالة ليست هنا" : "لم تصلنا التعديلات",
                               message: failure == .missing ? "ربما أن الرابط غير كامل." : "تأكّد من اتصالك، ثم جرّب مرة ثانية.",
                               actionTitle: failure == .missing ? "إلى اللجنة" : "جرّب مرة ثانية") {
                    if failure == .missing { app.paths[app.tab] = [] } else { Task { await load() } }
                }
            } else if let changes {
                if let status {
                    HStack(alignment: .top, spacing: 12) {
                        Icon("check", size: 19).foregroundStyle(Palette.accent)
                        Text(status).font(Typo.body(15)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.horizontal, 16).padding(.vertical, 12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.panel))
                    .accessibilityElement(children: .combine)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                if changes.isEmpty {
                    EmptyStateCard(heading: "لا تعديلات على هذه الحالة", message: "حين يعدّلها ضامنها، يظهر القديم والجديد هنا.",
                                   actionTitle: "إلى الحالة") { openCase() }
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(changes[0].caseTitle).font(Typo.body(17, .semibold)).foregroundStyle(Palette.ink)
                        Button(action: openCase) { TextLinkLabel(text: "افتح الحالة كاملة", weight: .medium) }
                            .buttonStyle(.plain).frame(minHeight: 44)
                    }
                    if let p = pending {
                        PendingChange(change: p) { message in
                            withAnimation(Motion.spring) { status = message ?? "تغيّر هذا التعديل وأنت تقرؤه. هذا ما هو عليه الآن." }
                            Task { await load() }
                        }
                        .id(p.id)
                    }
                    if !past.isEmpty {
                        if pending != nil { SectionTitle(title: "تعديلات سابقة").padding(.top, 8) }
                        VStack(spacing: 12) { ForEach(past) { PastChange(change: $0) } }
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 16) { Skeleton(height: 44, radius: Radius.row); Skeleton(height: 280, radius: Radius.card) }
                    .accessibilityElement().accessibilityLabel("نفتح التعديلات")
            }
        }
        .animation(Motion.spring, value: changes)
        .task { await load() }
    }

    private func load() async {
        failure = nil
        do { changes = try await app.services.committee.changes(caseId: id) }
        catch let e as ServiceError where e.status == 404 || e.status == 400 { failure = .missing }
        catch { failure = .error }
    }
    private func openCase() { app.push(.committeeCase(id)) }
}

// MARK: - Pending change (`Tc`)

private struct PendingChange: View {
    let change: CaseChange
    let onDecided: (String?) -> Void
    @Environment(AppState.self) private var app
    @State private var rejecting = false
    @State private var reason = ""
    @State private var attempted = false
    @State private var busy: Bool? = nil      // true approve, false reject
    @State private var error: String?
    private var short: Bool { reason.trimmingCharacters(in: .whitespacesAndNewlines).count < 5 }

    /// `bc`
    private var problem: String? {
        guard let p = change.problem else { return nil }
        return [
            "AMOUNT_BELOW_CONFIRMED": "وصل للحالة أكثر من المبلغ المقترح، فلا يمكن اعتماده. أرجعه للضامن مع السبب.",
            "AMOUNT_LOCKED": "اكتمل الجمع بعد أن أُرسل هذا التعديل، فلم يعد المبلغ يتغيّر. أرجعه للضامن مع السبب.",
            "TRACK_LOCKED": "تغيّر وضع الحالة بعد أن أُرسل هذا التعديل، فلم يعد نوعها يتغيّر. أرجعه للضامن مع السبب.",
        ][p] ?? "تغيّرت الحالة بعد أن أُرسل هذا التعديل، فلا يمكن اعتماده."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text(verbatim: "اقترحه \(change.proposedByName) \(Fmt.relative(change.proposedAt)). يرى الأعضاء النص الحالي حتى تعتمدوا المقترح.")
                .font(Typo.body(16)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            ChangeDiffList(change: change)
            if let problem { InlineAlert(text: problem) }
            if change.viewerCanDecide {
                if rejecting {
                    VStack(alignment: .leading, spacing: 16) {
                        InfaqTextArea(label: "لماذا لا تعتمدونه؟", text: Binding(get: { reason }, set: { reason = String($0.prefix(500)) }),
                                      maxLength: 500, helper: "يقرؤه الضامن، فيعرف ما يغيّره.",
                                      error: attempted && short ? "اكتب السبب ولو بكلمات قليلة." : nil, minHeight: 110)
                        if let error { InlineAlert(text: error) }
                        HStack(spacing: 12) {
                            Button("أرجعه للضامن") { Task { await decide(approve: false) } }
                                .buttonStyle(InfaqButtonStyle(variant: .primary, loading: busy == false))
                                .accessibilityIdentifier("change.reject.send")
                            Button("رجوع") { withAnimation(Motion.spring) { rejecting = false } }.buttonStyle(InfaqButtonStyle(variant: .text))
                                .accessibilityIdentifier("change.reject.back")
                        }
                    }
                    .transition(.opacity)
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        if let error { InlineAlert(text: error) }
                        if change.problem == nil {
                            Button("اعتمد التعديل") { Task { await decide(approve: true) } }
                                .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: busy == true))
                                .accessibilityIdentifier("change.approve")
                        }
                        Button("لا نعتمده") { withAnimation(Motion.spring) { rejecting = true } }
                            .buttonStyle(InfaqButtonStyle(variant: .secondary, size: .lg, fullWidth: true))
                            .disabled(busy != nil)
                            .accessibilityIdentifier("change.reject")
                    }
                }
            } else {
                Text("أنت ضامن هذه الحالة، فيقرّر فيها عضو آخر من اللجنة.")
                    .font(Typo.body(15)).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 16).padding(.vertical, 14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.panel))
            }
        }
        .animation(Motion.spring, value: error)
        .animation(Motion.spring, value: attempted && short)
    }

    private func decide(approve: Bool) async {
        guard busy == nil else { return }
        if !approve { attempted = true; if short { return } }
        UIApplication.shared.endEditing()
        busy = approve; error = nil
        do {
            if approve { try await app.services.committee.approveChange(id: change.id) }
            else { try await app.services.committee.rejectChange(id: change.id, reason: reason.trimmingCharacters(in: .whitespacesAndNewlines)) }
            busy = nil
            onDecided(approve ? "اعتُمد التعديل، والحالة الآن بنصّها الجديد." : "أُرجع التعديل للضامن مع السبب. الحالة كما كانت.")
        } catch let e as ServiceError where e.status == 409 {
            busy = nil; onDecided(nil)
        } catch let e as ServiceError where e.offline {
            busy = nil; error = "لست متصلًا الآن. أعد المحاولة حين يعود الاتصال."
        } catch {
            busy = nil; self.error = "ما قدرنا نحفظ القرار — جرّب مرة ثانية."
        }
    }
}

// MARK: - Past change (`Ec`)

private struct PastChange: View {
    let change: CaseChange
    @State private var open = false
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(Motion.spring) { open.toggle() } } label: {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Chip(change.status.label, tone: change.status.tone)
                        Text(change.changedFields.map(CaseChange.label).joined(separator: "، "))
                            .font(Typo.body(16, .medium)).foregroundStyle(Palette.ink).multilineTextAlignment(.leading).padding(.top, 4)
                        Text(verbatim: line).font(Typo.body(14)).foregroundStyle(Palette.faint).multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 0)
                    Icon("chevron", size: 18).foregroundStyle(Palette.faint).rotationEffect(.degrees(open ? -90 : 90)).environment(\.layoutDirection, .leftToRight)
                }
                .padding(.horizontal, 16).padding(.vertical, 14).frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isButton)
            .accessibilityValue(open ? "مفتوح" : "")
            if open {
                VStack(alignment: .leading, spacing: 20) {
                    if let r = change.reason {
                        (Text("السبب: ").foregroundStyle(Palette.muted) + Text(r).foregroundStyle(Palette.ink)).font(Typo.body(15))
                    }
                    ChangeDiffList(change: change)
                }
                .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 20)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .clipped()
    }
    private var line: String {
        var s = "\(change.proposedByName) \(Fmt.relative(change.proposedAt))"
        if let by = change.decidedByName, let at = change.decidedAt {
            s += " · \(change.status == .approved ? "اعتمده" : "أرجعه") \(by) \(Fmt.relative(at))"
        }
        return s
    }
}

// MARK: - Diff (`wc`/`Cc`/`Sc`/`xc`)

struct ChangeDiffList: View {
    let change: CaseChange
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(change.changedFields, id: \.self) { f in FieldDiff(change: change, field: f) }
        }
    }
}

private struct FieldDiff: View {
    let change: CaseChange
    let field: String
    private var pending: Bool { change.status == .pending }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Text(CaseChange.label(field)).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                if !CaseChange.publicFields.contains(field) {
                    Text("للجنة والضامن فقط").font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
            }
            .accessibilityAddTraits(.isHeader)
            let pair = values
            if CaseChange.shortFields.contains(field) {
                HStack(alignment: .top, spacing: 8) { box(pending ? "الآن" : "قبل", pair.0, quiet: true); box(pending ? "المقترح" : "بعد", pair.1, quiet: false) }
            } else {
                VStack(spacing: 8) { box(pending ? "الآن" : "قبل", pair.0, quiet: true); box(pending ? "المقترح" : "بعد", pair.1, quiet: false) }
            }
        }
    }

    private var values: (AttributedString, AttributedString) {
        let (b, a) = (change.before, change.after)
        if field == "evidence" {
            return (list(b.evidence, other: a.evidence, before: true), list(a.evidence, other: b.evidence, before: false))
        }
        let (x, y) = (CaseChange.value(b, field), CaseChange.value(a, field))
        let none = "لم يُكتب"
        guard !CaseChange.shortFields.contains(field), x != none, y != none else { return (AttributedString(x), AttributedString(y)) }
        let d = WordDiff.diff(x, y)
        return (render(d.before, before: true), render(d.after, before: false))
    }

    private func list(_ items: [String], other: [String], before: Bool) -> AttributedString {
        guard !items.isEmpty else { return AttributedString("لا شيء") }
        var out = AttributedString()
        for (i, e) in items.enumerated() {
            if i > 0 { out += AttributedString("\n") }
            out += AttributedString("• ")
            out += render([WordDiff.Piece(text: e, changed: !other.contains(e))], before: before)
        }
        return out
    }

    private func render(_ pieces: [WordDiff.Piece], before: Bool) -> AttributedString {
        var out = AttributedString()
        for p in pieces {
            var s = AttributedString(p.text)
            if p.changed && !p.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                if before {
                    s.strikethroughStyle = .single
                    s.strikethroughColor = UIColor(Palette.clayInk)
                    s.foregroundColor = Palette.muted
                } else {
                    s.backgroundColor = Palette.chip
                    s.foregroundColor = Palette.chipInk
                }
            }
            out += s
        }
        return out
    }

    private func box(_ label: String, _ value: AttributedString, quiet: Bool) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(Typo.body(13)).foregroundStyle(Palette.faint)
            Text(value).font(Typo.body(16)).foregroundStyle(Palette.ink).monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 16).padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(quiet ? Palette.paper2 : Palette.paper))
        .overlay { if !quiet { RoundedRectangle(cornerRadius: Radius.row, style: .continuous).strokeBorder(Palette.edge, lineWidth: 1) } }
        .accessibilityElement(children: .combine)
    }
}

/// `_c`/`vc`: word-level LCS diff; whitespace runs are kept as their own tokens.
enum WordDiff {
    struct Piece: Equatable { var text: String; var changed: Bool }

    static func tokens(_ s: String) -> [String] {
        var out: [String] = []
        var cur = ""
        var curSpace: Bool?
        for ch in s {
            let sp = ch.isWhitespace
            if curSpace == sp { cur.append(ch) } else {
                if !cur.isEmpty { out.append(cur) }
                cur = String(ch); curSpace = sp
            }
        }
        if !cur.isEmpty { out.append(cur) }
        return out
    }

    static func diff(_ a: String, _ b: String) -> (before: [Piece], after: [Piece]) {
        let n = tokens(a), r = tokens(b)
        guard n.count <= 600, r.count <= 600 else { return ([Piece(text: a, changed: false)], [Piece(text: b, changed: false)]) }
        let w = r.count + 1
        var t = [Int](repeating: 0, count: (n.count + 1) * w)
        for i in stride(from: n.count - 1, through: 0, by: -1) {
            for j in stride(from: r.count - 1, through: 0, by: -1) {
                t[i * w + j] = n[i] == r[j] ? t[(i + 1) * w + j + 1] + 1 : max(t[(i + 1) * w + j], t[i * w + j + 1])
            }
        }
        var o: [Piece] = [], s: [Piece] = []
        func push(_ arr: inout [Piece], _ text: String, _ changed: Bool) {
            if let last = arr.last, last.changed == changed || (text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && last.changed) {
                arr[arr.count - 1].text += text
            } else { arr.append(Piece(text: text, changed: changed)) }
        }
        var i = 0, j = 0
        while i < n.count || j < r.count {
            if i < n.count && j < r.count && n[i] == r[j] { push(&o, n[i], false); push(&s, r[j], false); i += 1; j += 1 }
            else if j >= r.count || (i < n.count && t[(i + 1) * w + j] >= t[i * w + j + 1]) { push(&o, n[i], true); i += 1 }
            else { push(&s, r[j], true); j += 1 }
        }
        return (split(o), split(s))
    }

    /// Changed runs lose their leading/trailing whitespace to unchanged pieces.
    private static func split(_ ps: [Piece]) -> [Piece] {
        ps.flatMap { p -> [Piece] in
            guard p.changed else { return [p] }
            let core = p.text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !core.isEmpty, let r = p.text.range(of: core) else { return [Piece(text: p.text, changed: false)] }
            return [Piece(text: String(p.text[..<r.lowerBound]), changed: false), Piece(text: core, changed: true),
                    Piece(text: String(p.text[r.upperBound...]), changed: false)].filter { !$0.text.isEmpty }
        }
    }
}
