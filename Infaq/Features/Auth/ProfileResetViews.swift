import SwiftUI

/// `/complete-profile` (`rd`): once, for members whose profile predates names and numbers.
struct CompleteProfileView: View {
    @Environment(AppState.self) private var app
    @State private var draft = ProfileDraft()
    @State private var showErrors = false
    @State private var loading = false
    @State private var error: String?
    @State private var shake = 0

    var body: some View {
        AuthScaffold {
            VStack(alignment: .leading, spacing: 8) {
                AuthTitle(text: "أكمل بياناتك")
                AuthLead(text: "مرة واحدة فقط — صار كل أعضاء الدائرة يسجّلون بأسمائهم وأرقامهم.")
            }
            .riseIn(0)
            if let error { Notice(kind: .error, text: error).transition(.move(edge: .top).combined(with: .opacity)) }
            ProfileFields(draft: $draft, showErrors: showErrors) { Task { await submit() } }
                .modifier(Shake(trigger: shake))
                .riseIn(1)
            Button("احفظ ونستمر") { Task { await submit() } }
                .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true, loading: loading))
                .accessibilityIdentifier("profile.save")
                .riseIn(2)
        }
        .animation(Motion.spring, value: error)
        .sensoryFeedback(.error, trigger: shake)
    }

    private func submit() async {
        guard !loading else { return }
        showErrors = true
        guard draft.errors.isEmpty else { shake += 1; return }
        loading = true; error = nil
        defer { loading = false }
        do {
            let u = try await app.services.auth.updateProfile(fullNameAr: draft.trimmedName, phone: ProfileDraft.normalisedPhone(draft.phone),
                                                              address: draft.address.trimmingCharacters(in: .whitespacesAndNewlines))
            UIApplication.shared.endEditing()
            app.land(u)
        } catch {
            self.error = "ما قدرنا نحفظ بياناتك — راجعها وجرّب مرة ثانية."; shake += 1
        }
    }
}

/// `/reset/:token` (`Q`): checking → invalid | form → done.
struct ResetPasswordView: View {
    @Environment(AppState.self) private var app
    let token: String
    enum Stage: Equatable { case checking, invalid, form(ResetInfo), done }
    @State private var stage: Stage = .checking
    @State private var password = ""
    @State private var confirm = ""
    @State private var attempted = false
    @State private var loading = false
    @State private var error: String?
    @State private var focusConfirm = 0
    @State private var shake = 0

    var body: some View {
        AuthScaffold {
            switch stage {
            case .checking:
                Skeleton(height: 160)
            case .invalid:
                VStack(alignment: .leading, spacing: 14) {
                    AuthTitle(text: "الرابط لم يعد صالحًا")
                    AuthLead(text: "رابط تغيير كلمة السرّ يُستخدم مرة واحدة ويصلح 24 ساعة. اطلب رابطًا جديدًا من الإدارة.")
                    Button("إلى تسجيل الدخول") { app.authRoute = .login }
                        .buttonStyle(InfaqButtonStyle(variant: .secondary))
                }
                .riseIn(0)
            case .form(let info):
                form(info)
            case .done:
                VStack(alignment: .leading, spacing: 14) {
                    AuthTitle(text: "تم تغيير كلمة السرّ")
                    AuthLead(text: "ادخل الآن بكلمة السرّ الجديدة.")
                    Button("تسجيل الدخول") { app.authRoute = .login }
                        .buttonStyle(InfaqButtonStyle(variant: .primary))
                }
                .riseIn(0)
                .accessibilityElement(children: .contain)
            }
        }
        .animation(Motion.spring, value: stage)
        .animation(Motion.spring, value: error)
        .sensoryFeedback(.error, trigger: shake)
        .sensoryFeedback(.success, trigger: stage) { _, s in s == .done }
        .task {
            do { stage = .form(try await app.services.auth.resetInfo(token: token)) } catch { stage = .invalid }
        }
    }

    private func form(_ info: ResetInfo) -> some View {
        let short = (!password.isEmpty && password.count < PasswordStrength.minLength) || (attempted && password.count < PasswordStrength.minLength)
        let mismatch = (!confirm.isEmpty && confirm != password) || (attempted && confirm != password)
        return VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 8) {
                AuthTitle(text: "كلمة سرّ جديدة")
                (Text(verbatim: info.name.map { "\($0) — " } ?? "") + Text(verbatim: "اسم المستخدم: ") + Text(verbatim: "\u{2066}\(info.username)\u{2069}"))
                    .font(Typo.body(14)).foregroundStyle(Palette.muted)
            }
            .riseIn(0)
            VStack(alignment: .leading, spacing: 18) {
                InfaqField(label: "كلمة السرّ الجديدة", text: $password, error: short ? "عشرة أحرف على الأقل" : nil,
                           secure: true, ltr: true, contentType: AppConfig.newPasswordContentType)
                    .submit(.next) { focusConfirm += 1 }
                InfaqField(label: "أعد كتابتها", text: $confirm, error: mismatch ? "لا تطابق كلمة السرّ أعلاه" : nil,
                           secure: true, ltr: true, contentType: AppConfig.newPasswordContentType)
                    .submit(.go) { Task { await submit() } }
                    .focus(on: focusConfirm)
                Text("بعد الحفظ تُغلق كل جلساتك على كل الأجهزة، وتدخل من جديد.").font(Typo.body(14)).foregroundStyle(Palette.faint)
                if let error { Notice(kind: .error, text: error).transition(.move(edge: .top).combined(with: .opacity)) }
            }
            .modifier(Shake(trigger: shake))
            .riseIn(1)
            Button("احفظ كلمة السرّ") { Task { await submit() } }
                .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true, loading: loading))
                .riseIn(2)
        }
        .animation(Motion.quick, value: short)
        .animation(Motion.quick, value: mismatch)
    }

    private func submit() async {
        guard !loading else { return }
        attempted = true
        guard password.count >= PasswordStrength.minLength, confirm == password else { shake += 1; return }
        loading = true; error = nil
        defer { loading = false }
        do {
            try await app.services.auth.resetPassword(token: token, password: password)
            UIApplication.shared.endEditing()
            stage = .done
        } catch let e as ServiceError where e.status == 410 {
            stage = .invalid
        } catch let e as ServiceError where e.status == 429 {
            error = "محاولات كثيرة متتالية — انتظر دقيقة ثم جرّب مرة ثانية."; shake += 1
        } catch {
            self.error = "ما قدرنا نحفظ كلمة السرّ — جرّب مرة ثانية."; shake += 1
        }
    }
}
