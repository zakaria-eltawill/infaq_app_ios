import SwiftUI

/// Phone auth header (`Zr`).
struct AuthHeader: View {
    var body: some View {
        HStack { LogoInline(); Spacer() }.padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 4)
    }
}

/// Text field (`z`): label 15 semibold, 52 box, focus/error borders, helper/error 13.
struct InfaqField<Trailing: View>: View {
    let label: String
    @Binding var text: String
    var placeholder = ""
    var error: String? = nil
    var helper: String? = nil
    var secure = false
    var ltr = false
    var suffix: String? = nil
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType? = nil
    var submitLabel: SubmitLabel = .return
    var onSubmit: () -> Void = {}
    /// Bump to move focus into this field (keyboard "next" chains).
    var focusToken = 0
    @ViewBuilder var trailing: () -> Trailing
    @FocusState private var focused: Bool

    func submit(_ label: SubmitLabel, _ action: @escaping () -> Void) -> Self { var c = self; c.submitLabel = label; c.onSubmit = action; return c }
    func focus(on token: Int) -> Self { var c = self; c.focusToken = token; return c }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
            HStack(spacing: 10) {
                Group {
                    if secure { SecureField("", text: $text, prompt: prompt) } else { TextField("", text: $text, prompt: prompt) }
                }
                .font(Typo.body(16)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .environment(\.layoutDirection, ltr ? .leftToRight : .rightToLeft)
                .multilineTextAlignment(ltr ? .trailing : .leading)   // web: dir=ltr + text-right
                .keyboardType(keyboard).textContentType(contentType)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .focused($focused)
                .submitLabel(submitLabel)
                .onSubmit(onSubmit)
                .onChange(of: focusToken) { focused = true }
                .accessibilityIdentifier("field.\(label)")
                .frame(height: 50)
                if let suffix { Text(suffix).font(Typo.body(14)).foregroundStyle(Palette.faint).padding(.trailing, 10) }
                trailing()
            }
            .padding(.leading, 16).padding(.trailing, 6)
            .frame(minHeight: 52)
            .background(RoundedRectangle(cornerRadius: Radius.field).fill(Palette.field))
            .overlay(RoundedRectangle(cornerRadius: Radius.field).strokeBorder(borderColor, lineWidth: error != nil || focused ? 2 : 1))
            .animation(Motion.quick, value: focused)
            if let error { Text(error).font(Typo.body(13)).foregroundStyle(Palette.clayInk).accessibilityAddTraits(.isStaticText) }
            else if let helper { Text(helper).font(Typo.body(13)).foregroundStyle(Palette.faint) }
        }
    }
    private var prompt: Text { Text(placeholder).foregroundStyle(Palette.faint) }
    private var borderColor: Color { error != nil ? Palette.clay : focused ? Palette.accent : Palette.edge }
}
extension InfaqField where Trailing == EmptyView {
    init(label: String, text: Binding<String>, placeholder: String = "", error: String? = nil, helper: String? = nil, secure: Bool = false,
         ltr: Bool = false, suffix: String? = nil, keyboard: UIKeyboardType = .default, contentType: UITextContentType? = nil) {
        self.init(label: label, text: text, placeholder: placeholder, error: error, helper: helper, secure: secure, ltr: ltr, suffix: suffix,
                  keyboard: keyboard, contentType: contentType, trailing: { EmptyView() })
    }
}

/// `/login` (`ra`). Copy is the web's; layout and motion are the iOS enhancement:
/// symbol travels in from the splash, content rises in, the form lives on a card, keyboard chains
/// «اسم المستخدم» → «كلمة السرّ» → sign in, and a failed attempt shakes the form with an error haptic.
struct LoginView: View {
    @Environment(AppState.self) private var app
    @Environment(\.brandNamespace) private var ns
    @State private var username = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var error: String?
    @State private var loading = false
    @State private var shake = 0
    @State private var passwordFocus = 0
    @State private var success = 0

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Palette.bg.ignoresSafeArea()
            // Brand watermark (decorative): the ear of wheat, very faint, bottom-left in RTL.
            LogoSymbol(height: 440)
                .opacity(0.045)
                .offset(x: -70, y: 90)
                .allowsHitTesting(false).accessibilityHidden(true)
                .riseIn(0)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 10) {
                        LogoSymbol(height: 30).brandSymbolGeometry(ns)
                        Text("إنفاق").font(Typo.wordmark(22)).foregroundStyle(Palette.emph).riseIn(1)
                        Spacer()
                    }
                    .padding(.top, 8)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("أهلًا بعودتك").font(Typo.display(34)).foregroundStyle(Palette.emph)
                        Text("الدفتر كما تركته.").font(Typo.body(16)).foregroundStyle(Palette.muted)
                    }
                    .padding(.top, 48).padding(.bottom, 24)
                    .riseIn(2)

                    VStack(alignment: .leading, spacing: 20) {
                        if let error { Notice(kind: .error, text: error).transition(.move(edge: .top).combined(with: .opacity)) }
                        InfaqField(label: "اسم المستخدم", text: $username, placeholder: "adam", ltr: true, contentType: .username)
                            .submit(.next) { passwordFocus += 1 }
                        InfaqField(label: "كلمة السرّ", text: $password, secure: !showPassword, ltr: true, contentType: .password) {
                            Button { withAnimation(Motion.bouncy) { showPassword.toggle() } } label: {
                                ZStack {
                                    Icon(showPassword ? "eye-off" : "eye", size: 19).foregroundStyle(Palette.muted)
                                        .id(showPassword)
                                        .transition(.scale(scale: 0.5).combined(with: .opacity))
                                }
                                .frame(width: 44, height: 44)
                            }
                            .accessibilityLabel(showPassword ? "أخفِ كلمة السرّ" : "أظهر كلمة السرّ")
                        }
                        .submit(.go) { Task { await submit() } }
                        .focus(on: passwordFocus)
                        Button("ادخل") { Task { await submit() } }
                            .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true, loading: loading))
                            .accessibilityIdentifier("login.submit")
                            .padding(.top, 4)
                    }
                    .padding(20)
                    .card(radius: Radius.dialog)
                    .modifier(Shake(trigger: shake))
                    .onChange(of: username) { withAnimation(Motion.quick) { error = nil } }
                    .onChange(of: password) { withAnimation(Motion.quick) { error = nil } }
                    .riseIn(3)

                    HStack(alignment: .top, spacing: 12) {
                        Icon("lock", size: 16).foregroundStyle(Palette.faint).padding(.top, 3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("نسيت كلمة السرّ؟").font(Typo.body(14, .semibold)).foregroundStyle(Palette.ink)
                            Text("اطلب من مشرف الدائرة رابط إعادة التعيين — لا نستعمل البريد ولا الرسائل.")
                                .font(Typo.body(13)).foregroundStyle(Palette.faint)
                        }
                    }
                    .padding(.top, 24).padding(.horizontal, 4)
                    .riseIn(4)
                }
                .padding(.horizontal, 24).padding(.bottom, 32)
                .background(Color.clear.contentShape(Rectangle()).onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                })
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
        }
        .sensoryFeedback(.error, trigger: shake)
        .sensoryFeedback(.success, trigger: success)
    }

    private func submit() async {
        guard !loading else { return }
        guard !username.isEmpty, !password.isEmpty else { fail("اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية."); return }
        loading = true; defer { loading = false }
        do {
            let u = try await app.services.auth.login(username: username, password: password)
            success += 1
            await app.signedIn(u)
        }
        catch let e as ServiceError {
            switch e.status {
            case 429: fail("محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية.")
            case 403: fail(e.code == "locked" ? "محاولات كثيرة متتالية — انتظر ربع ساعة ثم جرّب مرة ثانية." : "هذا الحساب موقوف حاليًا — تواصل مع مشرف الدائرة.")
            default: fail("اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية.")
            }
        } catch { fail("اسم المستخدم أو كلمة السرّ غير صحيحة — جرّب مرة ثانية.") }
    }

    private func fail(_ message: String) {
        withAnimation(Motion.spring) { error = message }
        shake += 1
    }
}

/// Horizontal shake for a rejected form (skipped with Reduce Motion).
struct Shake: ViewModifier {
    let trigger: Int
    @Environment(\.accessibilityReduceMotion) private var reduce
    func body(content: Content) -> some View {
        if reduce { content } else {
            content.keyframeAnimator(initialValue: 0.0, trigger: trigger) { c, x in c.offset(x: x) } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(-10, duration: 0.06); LinearKeyframe(9, duration: 0.07); LinearKeyframe(-6, duration: 0.07)
                    LinearKeyframe(4, duration: 0.06); SpringKeyframe(0, duration: 0.2)
                }
            }
        }
    }
}
