import SwiftUI

/// Radio card (`kc`): icon tile, title + hint, ring/check at the end; 2pt accent ring when chosen.
struct RadioCard: View {
    let title: String
    let hint: String
    let icon: String
    let checked: Bool
    var action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Icon(icon, size: 22).foregroundStyle(Palette.accent)
                    .frame(width: 44, height: 44).background(RoundedRectangle(cornerRadius: Radius.button).fill(Palette.chip))
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                    Text(hint).font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                ZStack {
                    if checked {
                        Circle().fill(Palette.accent)
                        Icon("check", size: 13).foregroundStyle(Palette.paper)
                    } else {
                        Circle().strokeBorder(Palette.edge, lineWidth: 1.5)
                    }
                }
                .frame(width: 22, height: 22)
                .transition(.scale.combined(with: .opacity))
            }
            .padding(.horizontal, 16).padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper))
            .overlay(RoundedRectangle(cornerRadius: Radius.row).strokeBorder(checked ? Palette.accent : Palette.edge, lineWidth: checked ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressScale(scale: 0.98))
        .animation(Motion.bouncy, value: checked)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(checked ? [.isButton, .isSelected] : .isButton)
    }
}

/// Toggle card (`Mc`): title + hint + switch; optional content revealed when on. Clay tone for «فكّ رقبة».
struct ToggleCard<Content: View>: View {
    let title: String
    let hint: String
    @Binding var isOn: Bool
    var clay = false
    @ViewBuilder var content: () -> Content
    var body: some View {
        let warm = clay && isOn
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.body(16, .semibold)).foregroundStyle(warm ? Palette.clayInk : Palette.ink)
                    Text(hint).font(Typo.body(14)).foregroundStyle(Palette.faint).fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                InfaqSwitch(isOn: $isOn, tint: clay ? Palette.clayInk : Palette.solid)
                    .accessibilityLabel(title)
            }
            if isOn {
                VStack(alignment: .leading, spacing: 16) { content() }
                    .padding(.top, 16).padding(.bottom, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 18).padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: Radius.card).fill(Palette.paper))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).strokeBorder(warm ? Palette.clay : Palette.edge, lineWidth: warm ? 1.5 : 1))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .animation(.easeOut(duration: 0.26), value: isOn)
    }
}
extension ToggleCard where Content == EmptyView {
    init(title: String, hint: String, isOn: Binding<Bool>, clay: Bool = false) {
        self.init(title: title, hint: hint, isOn: isOn, clay: clay) { EmptyView() }
    }
}

/// Field-level error line (`jc`).
struct FieldError: View {
    let text: String?
    var body: some View {
        if let text { Text(text).font(Typo.body(13)).foregroundStyle(Palette.clayInk).transition(.opacity) }
    }
}

/// Wrapping row of capsule chips (category picker).
struct ChipFlow: Layout {
    var spacing: CGFloat = 8
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(proposal.width ?? .infinity, subviews)
        let h = rows.reduce(0) { $0 + $1.height } + CGFloat(max(0, rows.count - 1)) * spacing
        return CGSize(width: proposal.width ?? rows.map(\.width).max() ?? 0, height: h)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in arrange(bounds.width, subviews) {
            var x = bounds.minX
            for i in row.items {
                let s = subviews[i].sizeThatFits(.unspecified)
                subviews[i].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
                x += s.width + spacing
            }
            y += row.height + spacing
        }
    }
    private struct Row { var items: [Int] = []; var width: CGFloat = 0; var height: CGFloat = 0 }
    private func arrange(_ maxW: CGFloat, _ subviews: Subviews) -> [Row] {
        var rows = [Row()]
        for i in subviews.indices {
            let s = subviews[i].sizeThatFits(.unspecified)
            if !rows[rows.count - 1].items.isEmpty && rows[rows.count - 1].width + spacing + s.width > maxW { rows.append(Row()) }
            var r = rows[rows.count - 1]
            r.width += (r.items.isEmpty ? 0 : spacing) + s.width
            r.height = max(r.height, s.height)
            r.items.append(i)
            rows[rows.count - 1] = r
        }
        return rows
    }
}

/// Category chips (`Ti` radio group): solid when chosen, outlined otherwise.
struct CategoryPicker: View {
    @Binding var selection: Category?
    var body: some View {
        ChipFlow {
            ForEach(Category.allCases, id: \.self) { c in
                let on = selection == c
                Button { withAnimation(Motion.spring) { selection = c } } label: {
                    Text(c.label).font(Typo.body(15, .medium))
                        .foregroundStyle(on ? Palette.onSolid : Palette.muted)
                        .padding(.horizontal, 16).frame(minHeight: 44)
                        .background(Capsule().fill(on ? Palette.solid : Palette.paper))
                        .overlay(Capsule().strokeBorder(on ? .clear : Palette.edge, lineWidth: 1))
                }
                .buttonStyle(PressScale(scale: 0.96))
                .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            }
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}

/// Optional date field (`nc` with a placeholder): shows «d month YYYY» or the placeholder,
/// and opens the system calendar in a popover. Dates before `from` can't be picked.
struct OptionalDateField: View {
    let label: String
    @Binding var date: Date?
    var placeholder: String
    var from: Date = Calendar.current.startOfDay(for: .now)
    @State private var picking = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
            Button { picking = true } label: {
                HStack(spacing: 10) {
                    Text(date.map(Fmt.fullDate) ?? placeholder).font(Typo.body(16)).monospacedDigit()
                        .foregroundStyle(date == nil ? Palette.faint : Palette.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Icon("calendar", size: 19).foregroundStyle(Palette.muted)
                }
                .padding(.horizontal, 16).frame(minHeight: 52)
                .background(RoundedRectangle(cornerRadius: Radius.field).fill(Palette.field))
                .overlay(RoundedRectangle(cornerRadius: Radius.field).strokeBorder(picking ? Palette.accent : Palette.edge, lineWidth: picking ? 2 : 1))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityValue(date.map(Fmt.fullDate) ?? placeholder)
            .popover(isPresented: $picking) {
                DatePicker(label, selection: Binding(get: { date ?? from }, set: { date = $0; picking = false }),
                           in: from..., displayedComponents: .date)
                    .datePickerStyle(.graphical).labelsHidden().tint(Palette.accent)
                    .environment(\.locale, Locale(identifier: "ar"))
                    .padding(12).frame(width: 340)
                    .presentationCompactAdaptation(.popover)
            }
        }
    }
}

/// Evidence list + inline add form (`Lc` evidence block and `Ic`).
struct EvidenceEditor: View {
    @Binding var draft: CaseDraft
    var problem: String?
    @State private var consent = false
    @State private var tried = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("الإثباتات").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            if !draft.evidence.isEmpty {
                VStack(spacing: 8) {
                    ForEach(Array(draft.evidence.enumerated()), id: \.offset) { i, t in
                        HStack(spacing: 12) {
                            Icon("method-report", size: 20).foregroundStyle(Palette.accent)
                            VStack(alignment: .leading, spacing: 0) {
                                Text(t).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                                Text("قدّمه أهل الحالة بأنفسهم").font(Typo.body(13)).foregroundStyle(Palette.faint)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Button { withAnimation(Motion.spring) { _ = draft.evidence.remove(at: i) } } label: {
                                Icon("close", size: 16).foregroundStyle(Palette.muted).frame(width: 44, height: 44)
                            }
                            .accessibilityLabel(Text(verbatim: "أزل: \(t)"))
                        }
                        .padding(.leading, 16).padding(.trailing, 6).padding(.vertical, 8)
                        .background(RoundedRectangle(cornerRadius: Radius.field).fill(Palette.paper))
                        .overlay(RoundedRectangle(cornerRadius: Radius.field).strokeBorder(Palette.edge, lineWidth: 1))
                        .transition(.asymmetric(insertion: .scale(scale: 0.96).combined(with: .opacity), removal: .opacity))
                    }
                }
            }
            if let text = draft.newEvidence {
                addForm(text)
            } else if draft.evidence.count < 20 {
                Button { withAnimation(Motion.spring) { draft.newEvidence = ""; consent = false; tried = false } } label: {
                    HStack(spacing: 8) { Icon("plus", size: 18); Text("أضف إثباتًا") }
                }
                .buttonStyle(InfaqButtonStyle(variant: .tertiary))
                .accessibilityIdentifier("evidence.add")
            }
            Text("الصور المسموحة هي ما قدّمه أهل الحالة بأنفسهم، لمكان أو ورقة — لا يلتقط الأعضاء صورًا لأحد، ولا صور لأشخاص أبدًا.")
                .font(Typo.body(14)).foregroundStyle(Palette.faint).fixedSize(horizontal: false, vertical: true)
        }
        .animation(Motion.spring, value: draft.newEvidence == nil)
    }

    private func addForm(_ text: String) -> some View {
        let tooShort = text.trimmingCharacters(in: .whitespacesAndNewlines).count < 5
        return VStack(alignment: .leading, spacing: 12) {
            InfaqField(label: "ما الإثبات؟", text: Binding(get: { draft.newEvidence ?? "" }, set: { draft.newEvidence = String($0.prefix(300)) }),
                       error: tried && tooShort ? "صفه بكلمات قليلة، مثل: تقدير التكلفة من المقاول." : problem,
                       helper: "صف الورقة أو الصورة واحتفظ بها عندك — تطلبها منك اللجنة إن احتاجتها.")
                .focus(on: 1)
            Button { withAnimation(Motion.quick) { consent.toggle() } } label: {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 7).fill(consent ? Palette.solid : Palette.paper)
                        RoundedRectangle(cornerRadius: 7).strokeBorder(consent ? .clear : Palette.edge, lineWidth: 1.5)
                        if consent { Icon("check", size: 15).foregroundStyle(Palette.onSolid) }
                    }
                    .frame(width: 24, height: 24)
                    Text("قدّمه أهل الحالة بأنفسهم").font(Typo.body(15)).foregroundStyle(Palette.ink)
                }
                .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(consent ? [.isButton, .isSelected] : .isButton)
            .sensoryFeedback(.selection, trigger: consent)
            FieldError(text: tried && !consent ? "لا نقبل إلا ما قدّمه أهل الحالة بأنفسهم." : nil)
            HStack(spacing: 12) {
                Button("أضفه") {
                    tried = true
                    guard !tooShort, consent else { return }
                    withAnimation(Motion.spring) {
                        draft.evidence.append(text.trimmingCharacters(in: .whitespacesAndNewlines)); draft.newEvidence = nil
                    }
                }
                .buttonStyle(InfaqButtonStyle(variant: .secondary))
                .accessibilityIdentifier("evidence.confirm")
                Button("إلغاء") { withAnimation(Motion.spring) { draft.newEvidence = nil } }
                    .buttonStyle(InfaqButtonStyle(variant: .text))
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: Radius.row).fill(Palette.paper))
        .overlay(RoundedRectangle(cornerRadius: Radius.row).strokeBorder(Palette.rule, lineWidth: 1))
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
