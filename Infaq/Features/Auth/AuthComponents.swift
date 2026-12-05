import SwiftUI

/// Phone auth header (`Zr`): symbol 30 + «إنفاق» wordmark 22. Carries the brand morph from the splash.
struct AuthHeader: View {
    @Environment(\.brandNamespace) private var ns
    var body: some View {
        HStack(spacing: 10) {
            LogoSymbol(height: 30).brandSymbolGeometry(ns)
            Text("إنفاق").font(Typo.wordmark(22)).foregroundStyle(Palette.emph)
            Spacer()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("إنفاق")
    }
}

/// Auth layout (`Qr`) on a phone: header, then a column (gap 22) on the page background.
/// Scrolls, dismisses the keyboard on drag or a tap outside the fields; content rises in.
struct AuthScaffold<Content: View>: View {
    var header = true
    @ViewBuilder var content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                if header { AuthHeader().padding(.top, 8).padding(.bottom, 4) }
                content()
            }
            .padding(.horizontal, 24).padding(.bottom, 32)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.clear.contentShape(Rectangle()).onTapGesture { UIApplication.shared.endEditing() })
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Palette.bg.ignoresSafeArea())
    }
}

extension UIApplication {
    func endEditing() { sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }
}

/// Auth page heading: display semibold, 1.35 line height, emph.
struct AuthTitle: View {
    let text: String
    var size: CGFloat = 30
    var body: some View {
        Text(text).font(Typo.display(size)).foregroundStyle(Palette.emph)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

struct AuthLead: View {
    let text: String
    var size: CGFloat = 16
    var body: some View {
        Text(text).font(Typo.body(size)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
    }
}

/// Profile fields (`wi`): name (optional), WhatsApp number, address, and the privacy note.
struct ProfileFields: View {
    @Binding var draft: ProfileDraft
    var showErrors: Bool
    var hideName = false
    var onDone: () -> Void = {}
    @State private var focusPhone = 0

    var body: some View {
        let e = showErrors ? draft.errors : .init()
        VStack(alignment: .leading, spacing: 18) {
            if !hideName {
                InfaqField(label: "الاسم الكامل", text: $draft.fullNameAr, placeholder: "الاسم الثلاثي بالعربية",
                           error: e.fullNameAr, contentType: .name)
                    .submit(.next) { focusPhone += 1 }
            }
            InfaqField(label: "رقم الواتساب", text: $draft.phone, error: e.phone, helper: "مع رمز الدولة — الرقم الذي يصلك عليه الواتساب.",
                       ltr: true, keyboard: .phonePad, contentType: .telephoneNumber)
                .focus(on: focusPhone)
            InfaqField(label: "عنوان السكن", text: $draft.address, placeholder: "الحي، المدينة", error: e.address, contentType: .fullStreetAddress)
                .submit(.done, onDone)
            Text("إن ضمنتَ حالة، يرى الأعضاء اسمك ورقم واتسابك للتواصل معك. عنوانك لا تراه إلا اللجنة والإدارة. رقمك وعنوانك محفوظان مشفّرين.")
                .font(Typo.body(13)).foregroundStyle(Palette.faint).fixedSize(horizontal: false, vertical: true)
        }
        .animation(Motion.quick, value: e)
    }
}

/// Four-bar strength meter under a new password.
struct PasswordMeter: View {
    let password: String
    var body: some View {
        let r = PasswordStrength.rate(password)
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                ForEach(1...4, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 2).fill(i <= r.bars ? Palette.accent : Palette.panel).frame(height: 4)
                }
            }
            .accessibilityHidden(true)
            .animation(.easeOut(duration: 0.2), value: r.bars)
            Text(r.label).font(Typo.body(13)).foregroundStyle(Palette.muted)
                .contentTransition(.opacity)
        }
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}

/// Eye toggle for password fields (`xi`).
struct PasswordEye: View {
    @Binding var shown: Bool
    var body: some View {
        Button { withAnimation(Motion.bouncy) { shown.toggle() } } label: {
            ZStack {
                Icon(shown ? "eye-off" : "eye", size: 19).foregroundStyle(Palette.muted)
                    .id(shown).transition(.scale(scale: 0.5).combined(with: .opacity))
            }
            .frame(width: 44, height: 44)
        }
        .accessibilityLabel(shown ? "أخفِ كلمة السرّ" : "أظهر كلمة السرّ")
    }
}

/// Hold-to-sign (`Ri`): locked until every pledge is read; hold 1.25 s while a fill sweeps from the
/// reading edge; releasing early rewinds in 200 ms. iOS adds a soft haptic tick as the hold starts and
/// a success haptic when it lands. VoiceOver users sign with the default action.
struct HoldToSign: View {
    var locked: Bool
    var duration: Duration = .milliseconds(1250)
    var texts: HoldTexts = .charter
    var onConfirm: () -> Void
    enum Stage { case ready, holding, done }
    @State private var stage: Stage = .ready
    @State private var fill: CGFloat = 0
    @State private var hold: Task<Void, Never>?

    var body: some View {
        Group {
            if locked { lockedView } else if stage == .done { doneView } else { readyView }
        }
        .animation(.easeOut(duration: 0.25), value: stage)
        .animation(.easeOut(duration: 0.25), value: locked)
        .sensoryFeedback(.impact(weight: .light), trigger: stage) { (_: Stage, new: Stage) -> Bool in new == Stage.holding }
        .sensoryFeedback(.success, trigger: stage) { (_: Stage, new: Stage) -> Bool in new == Stage.done }
        .onDisappear { hold?.cancel() }
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 14) }

    private var lockedView: some View {
        label("hold-lock", texts.locked)
            .foregroundStyle(Palette.disabledInk)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(shape.fill(Palette.disabledBg))
            .overlay(shape.strokeBorder(Palette.disabledRule, lineWidth: 1))
            .accessibilityElement(children: .combine)
    }

    private var doneView: some View {
        label("hold-check", texts.done)
            .foregroundStyle(Palette.onSolid)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(shape.fill(Palette.solid))
            .transition(.opacity.combined(with: .scale(scale: 0.97)))
    }

    private var fillLayer: some View {
        // Leading = right in RTL: the fill grows from the edge the reader starts at.
        GeometryReader { g in Palette.holdFill.frame(width: g.size.width * fill) }
    }

    private var readyView: some View {
        let press = DragGesture(minimumDistance: 0).onChanged { _ in begin() }.onEnded { _ in release() }
        return label("hold-key", stage == .holding ? texts.holding : texts.ready)
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(alignment: .leading) { fillLayer }
            .background(Palette.paper)
            .clipShape(shape)
            .overlay(shape.strokeBorder(Palette.accent, lineWidth: 2))
            .scaleEffect(stage == .holding ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: stage)
            .contentShape(Rectangle())
            .gesture(press)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(texts.accessibility)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { begin() }
            .accessibilityIdentifier(texts.identifier)
    }

    private func label(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 10) { Icon(icon, size: 18); Text(text).font(Typo.body(16, .semibold)).contentTransition(.opacity) }
    }

    private func begin() {
        guard !locked, stage == .ready else { return }
        stage = .holding
        withAnimation(.linear(duration: duration.seconds)) { fill = 1 }
        hold = Task {
            try? await Task.sleep(for: duration)
            guard !Task.isCancelled else { return }
            stage = .done
            onConfirm()
        }
    }
    private func release() {
        guard stage == .holding else { return }
        hold?.cancel(); hold = nil
        stage = .ready
        withAnimation(.timingCurve(0.23, 1, 0.32, 1, duration: 0.2)) { fill = 0 }
    }
}

/// Labels for each hold stage (web `Ri` `text` + `label`).
struct HoldTexts {
    var locked = ""
    var ready: String
    var holding = "واصل الضغط…"
    var done: String
    var accessibility: String
    var identifier: String
    static let charter = HoldTexts(locked: "أكمل القراءة حتى النهاية أولًا", ready: "اضغط مطوّلًا لتوقّع", done: "وقّعتَ الميثاق",
                                   accessibility: "اضغط مطوّلًا لتوقيع الميثاق", identifier: "charter.hold")
    static let trust = HoldTexts(ready: "اضغط مطوّلًا للتوقيع", done: "نرسلها للجنة",
                                 accessibility: "اضغط مطوّلًا لتوقيع شهادة الأمانة", identifier: "newcase.hold")
}

extension Duration {
    var seconds: Double { Double(components.seconds) + Double(components.attoseconds) / 1e18 }
}
