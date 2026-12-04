import SwiftUI

/// `/join/:token` → `/register/:token` (#1 حسابك · #2 الميثاق · #3 التعريف) in one navigation stack.
/// The web keeps the steps in the URL hash; here each step is pushed, so the system back button and
/// swipe-back replace browser history.
struct JoinFlowView: View {
    @Environment(AppState.self) private var app
    @State private var model: RegisterModel
    @State private var path: [RegisterStep] = []
    private let startAtRegister: Bool

    init(token: String, startAtRegister: Bool = false) {
        _model = State(initialValue: RegisterModel(token: token))
        self.startAtRegister = startAtRegister
    }

    var body: some View {
        NavigationStack(path: $path) {
            JoinView(model: model) { path.append(.account) }
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: RegisterStep.self) { step in
                    Group {
                        switch step {
                        case .account: RegisterAccountStep(model: model) { path.append(.charter) }
                        case .charter: RegisterCharterStep(model: model) { path.append(.profile) }
                        case .profile: RegisterProfileStep(model: model) { path = [.account] }
                        }
                    }
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .principal) { BrandLockup() } }
                    .toolbarBackground(.hidden, for: .navigationBar)
                }
        }
        // `/register/:token` with a valid invite opens straight on step 1 (else it stays on /join).
        .onChange(of: model.invite) { _, invite in
            if startAtRegister, invite != nil, path.isEmpty { path = [.account] }
        }
    }
}

enum RegisterStep: Hashable { case account, charter, profile }

/// Small logo lockup for the navigation bar on pushed auth steps.
struct BrandLockup: View {
    var body: some View {
        HStack(spacing: 8) {
            LogoSymbol(height: 22)
            Text("إنفاق").font(Typo.wordmark(17)).foregroundStyle(Palette.emph)
        }
        .accessibilityElement(children: .ignore).accessibilityLabel("إنفاق")
    }
}

@Observable
final class RegisterModel {
    let token: String
    enum Load: Equatable { case loading, failed, valid, rejected(InviteRejection) }
    var load: Load = .loading
    var invite: Invite?
    var profile = ProfileDraft()          // the name from step 1 lives here too
    var username = ""
    var password = ""
    var showPassword = false
    var taken: String?                    // lower-cased username the server said is taken
    var attempted: Int?                   // step whose errors are showing (web `v`)
    var signed = false
    var loading = false
    var error: String?

    init(token: String) { self.token = token }

    /// Web `/^[a-zA-Z0-9_]{3,32}$/`
    var usernameValid: Bool { (3...32).contains(username.unicodeScalars.count) && username.unicodeScalars.allSatisfy(isASCIIWordChar) }
    var isTaken: Bool { taken != nil && taken == username.lowercased() }
    /// Step 1 can continue (web `te`).
    var accountValid: Bool { profile.errors.fullNameAr == nil && usernameValid && !isTaken && password.count >= PasswordStrength.minLength }

    var usernameError: String? {
        if isTaken {
            let u30 = String(username.prefix(30)), u31 = String(username.prefix(31))
            return "هذا الاسم مأخوذ — جرّب «\u{2066}\(u30)_a\u{2069}» أو «\u{2066}\(u31)2\u{2069}»."
        }
        let badChars = !username.unicodeScalars.allSatisfy(isASCIIWordChar)
        if badChars || (attempted == 1 && !usernameValid) { return "ثلاثة أحرف أو أكثر: أحرف إنجليزية أو أرقام أو (_) فقط" }
        return nil
    }
}

// MARK: /join/:token

struct JoinView: View {
    @Environment(AppState.self) private var app
    @Bindable var model: RegisterModel
    var onJoin: () -> Void

    var body: some View {
        AuthScaffold {
            switch model.load {
            case .loading:
                VStack(alignment: .leading, spacing: 16) {
                    Skeleton(height: 44, width: 224, radius: 22)
                    Skeleton(height: 48).containerRelativeFrame(.horizontal) { w, _ in (w - 48) * 0.8 }
                    Skeleton(height: 96)
                }
            case .failed:
                Notice(kind: .error, text: "ما قدرنا نفتح الدعوة — جرّب مرة ثانية.")
                Button("جرّب مرة ثانية") { Task { await load() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true))
            case .rejected(let r):
                rejected(r)
            case .valid:
                if let invite = model.invite { valid(invite) }
            }
        }
        .task { if model.load == .loading { await load() } }
        .animation(Motion.spring, value: model.load)
    }

    private func load() async {
        withAnimation { model.load = .loading }
        do {
            let i = try await app.services.auth.invite(token: model.token)
            model.invite = i
            withAnimation { model.load = .valid }
        } catch let r as InviteRejection {
            withAnimation { model.load = .rejected(r) }
        } catch {
            withAnimation { model.load = .failed }
        }
    }

    // MARK: Valid invite
    private func valid(_ i: Invite) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 12) {
                Text(String(i.inviterName.prefix(1)))
                    .font(Typo.body(17, .semibold)).foregroundStyle(Palette.chipInk)
                    .frame(width: 44, height: 44).background(Circle().fill(Palette.chip))
                VStack(alignment: .leading, spacing: 2) {
                    Text(i.inviterName).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                    Text("مشرف الدائرة · أرسل لك هذه الدعوة").font(Typo.body(13)).foregroundStyle(Palette.faint)
                }
            }
            .accessibilityElement(children: .combine)
            .riseIn(0)

            VStack(alignment: .leading, spacing: 10) {
                AuthTitle(text: "دعاك \(i.inviterFirstName) إلى دائرة إنفاق", size: 32)
                AuthLead(text: "دائرة خاصة للعائلة والأصدقاء: نوحّد إنفاقنا الشهري في حالة واحدة تكتمل قبل أن تُفتح غيرها، ويوصلها ضامن يعرف أهلها — بستر وكرامة.")
            }
            .riseIn(1)

            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(Self.promises.enumerated()), id: \.offset) { n, p in
                    HStack(alignment: .top, spacing: 12) {
                        GrainShape().fill(Palette.gold).frame(width: 14, height: 22).padding(.top, 4)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(p.0).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                            Text(p.1).font(Typo.body(14)).foregroundStyle(Palette.muted)
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .riseIn(2 + n)
                }
            }

            AyahFrame(ayah: .baqara261).riseIn(5)

            VStack(alignment: .leading, spacing: 10) {
                Button("انضم إلى الدائرة", action: onJoin)
                    .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true))
                    .accessibilityIdentifier("join.accept")
                Text("الانضمام بدعوة فقط — هذا الرابط يعمل مرة واحدة، وينتهي بعد 7 أيام.")
                    .font(Typo.body(13)).foregroundStyle(Palette.faint).fixedSize(horizontal: false, vertical: true)
            }
            .riseIn(6)
        }
    }

    static let promises: [(String, String)] = [
        ("حالة واحدة في كل مرة", "تكتمل قبل أن تُفتح غيرها."),
        ("ضامن يعرف أهلها", "يستلم ويوصل ويوثّق بيده."),
        ("ستر كامل", "لا أسماء ولا مبالغ تُعلن — أبدًا."),
    ]

    // MARK: Invalid invite
    @ViewBuilder private func rejected(_ r: InviteRejection) -> some View {
        switch r.state {
        case .expired:
            invalid("انتهت مدّة هذه الدعوة",
                    "الدعوات تعمل سبعة أيام فقط، حفاظًا على الدائرة. اطلب من \(r.inviterFirstName) رابطًا جديدًا — يصلك في دقيقة.") { whatsApp }
        case .used:
            invalid("استُخدمت هذه الدعوة من قبل",
                    "كل دعوة تفتح الباب لشخص واحد. إن كان لك حساب، ادخل به. وإن لم يكن، اطلب من \(r.inviterFirstName) دعوة باسمك.") {
                Button("لديّ حساب — ادخل") { app.authRoute = .login }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, size: .lg, fullWidth: true))
            }
        case .revoked, .unknown:
            invalid("هذه الدعوة لم تعد صالحة", "اطلب من مشرف الدائرة رابطًا جديدًا.") { whatsApp }
        }
    }

    private func invalid<A: View>(_ title: String, _ body: String, @ViewBuilder action: () -> A) -> some View {
        VStack(spacing: 22) {
            VStack(spacing: 16) {
                Icon("link-broken", size: 30).foregroundStyle(Palette.muted)
                    .frame(width: 72, height: 72).background(Circle().fill(Palette.panel))
                AuthTitle(text: title, size: 28).multilineTextAlignment(.center)
                AuthLead(text: body).multilineTextAlignment(.center)
            }
            .padding(.top, 40)
            .riseIn(0)
            VStack(spacing: 10) { action() }.riseIn(1)
        }
        .frame(maxWidth: .infinity)
    }

    private var whatsApp: some View {
        let text = "السلام عليكم، انتهت مدّة دعوتي إلى دائرة إنفاق — هل ترسل لي رابطًا جديدًا؟"
        var c = URLComponents(string: "https://wa.me/")!
        c.queryItems = [URLQueryItem(name: "text", value: text)]
        return Link("اطلب دعوة جديدة عبر واتساب", destination: c.url!)
            .buttonStyle(InfaqButtonStyle(variant: .secondary, size: .lg, fullWidth: true))
    }
}

// MARK: /register #1 حسابك

struct RegisterAccountStep: View {
    @Environment(AppState.self) private var app
    @Bindable var model: RegisterModel
    var next: () -> Void
    @State private var focusUser = 0
    @State private var focusPass = 0
    @State private var shake = 0

    var body: some View {
        AuthScaffold(header: false) {
            StepBar(labels: ["حسابك", "الميثاق", "التعريف"], current: 1, label: "خطوات الانضمام")
            VStack(alignment: .leading, spacing: 8) {
                AuthTitle(text: "أهلًا بك في الدائرة")
                AuthLead(text: "حساب بسيط يحفظ مساهماتك لك وحدك.")
            }
            .riseIn(0)
            VStack(alignment: .leading, spacing: 18) {
                InfaqField(label: "اسمك كما يعرفك أهل الدائرة", text: $model.profile.fullNameAr, placeholder: "آدم عبدالله",
                           error: model.attempted == 1 ? model.profile.errors.fullNameAr : nil,
                           helper: "يراه المشرف واللجنة، ولا يظهر لبقية الأعضاء إلا إن ضمنتَ حالة.", contentType: .name)
                    .submit(.next) { focusUser += 1 }
                InfaqField(label: "اسم المستخدم", text: $model.username, placeholder: "adam", error: model.usernameError,
                           helper: "تدخل به فقط. لا بريد ولا رقم هاتف.", ltr: true, keyboard: .asciiCapable, contentType: .username)
                    .submit(.next) { focusPass += 1 }
                    .focus(on: focusUser)
                VStack(alignment: .leading, spacing: 10) {
                    let short = model.attempted == 1 && model.password.count < PasswordStrength.minLength
                    InfaqField(label: "كلمة السرّ", text: $model.password, error: short ? "عشرة أحرف على الأقل" : nil,
                               secure: !model.showPassword, ltr: true, contentType: AppConfig.newPasswordContentType) {
                        PasswordEye(shown: $model.showPassword)
                    }
                    .submit(.go) { Task { await submit() } }
                    .focus(on: focusPass)
                    if !model.password.isEmpty && !short { PasswordMeter(password: model.password) }
                }
                .animation(Motion.quick, value: model.password.isEmpty)
            }
            .modifier(Shake(trigger: shake))
            .riseIn(1)
            VStack(alignment: .leading, spacing: 10) {
                Button("التالي: الميثاق") { Task { await submit() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true, loading: model.loading))
                    .accessibilityIdentifier("register.next")
                Text("بالدخول تقبل أن الدائرة خاصة، وأن ما تراه فيها أمانة.")
                    .font(Typo.body(13)).foregroundStyle(Palette.faint)
            }
            .riseIn(2)
        }
        .animation(Motion.quick, value: model.usernameError)
        .onChange(of: model.username) { _, v in
            let t = String(v.trimmingCharacters(in: .whitespaces).prefix(32))
            if t != v { model.username = t }
        }
        // Availability check, 400 ms after typing stops.
        .task(id: model.username) {
            guard model.usernameValid else { return }
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            let u = model.username
            if await app.services.auth.usernameAvailable(token: model.token, username: u) == false { model.taken = u.lowercased() }
        }
        .sensoryFeedback(.error, trigger: shake)
    }

    private func submit() async {
        guard !model.loading else { return }
        model.attempted = 1; model.error = nil
        guard model.accountValid else { shake += 1; return }
        model.loading = true
        let ok = await app.services.auth.usernameAvailable(token: model.token, username: model.username)
        model.loading = false
        if ok == false { model.taken = model.username.lowercased(); shake += 1; return }
        UIApplication.shared.endEditing()
        next()
    }
}

// MARK: /register #2 الميثاق

struct RegisterCharterStep: View {
    @Bindable var model: RegisterModel
    var next: () -> Void
    var body: some View {
        CharterSigningView(version: model.invite?.charterVersion ?? 1, month: model.invite?.charterMonth ?? "", header: false, onSigned: {
            model.signed = true
            Task { try? await Task.sleep(for: .milliseconds(900)); next() }
        }) {
            StepBar(labels: ["حسابك", "الميثاق", "التعريف"], current: 2, label: "خطوات الانضمام")
        }
    }
}

// MARK: /register #3 التعريف

struct RegisterProfileStep: View {
    @Environment(AppState.self) private var app
    @Bindable var model: RegisterModel
    /// 409: the username was taken meanwhile → back to step 1.
    var backToAccount: () -> Void
    @State private var shake = 0

    var body: some View {
        AuthScaffold(header: false) {
            StepBar(labels: ["حسابك", "الميثاق", "التعريف"], current: 3, label: "خطوات الانضمام")
            AuthTitle(text: "أكمل بياناتك").riseIn(0)
            if let e = model.error { Notice(kind: .error, text: e).transition(.move(edge: .top).combined(with: .opacity)) }
            ProfileFields(draft: $model.profile, showErrors: model.attempted == 3, hideName: true) { Task { await submit() } }
                .modifier(Shake(trigger: shake))
                .riseIn(1)
            Button("أنشئ حسابك") { Task { await submit() } }
                .buttonStyle(InfaqButtonStyle(variant: .primary, size: .xl, fullWidth: true, loading: model.loading))
                .accessibilityIdentifier("register.create")
                .riseIn(2)
        }
        .animation(Motion.spring, value: model.error)
        .sensoryFeedback(.error, trigger: shake)
    }

    private func submit() async {
        guard !model.loading else { return }
        model.attempted = 3
        guard model.profile.errors.isEmpty, let invite = model.invite else { shake += 1; return }
        model.loading = true; model.error = nil
        defer { model.loading = false }
        let p = model.profile
        do {
            let u = try await app.services.auth.register(token: model.token, Registration(
                username: model.username, password: model.password, fullNameAr: p.trimmedName,
                phone: ProfileDraft.normalisedPhone(p.phone), address: p.address.trimmingCharacters(in: .whitespacesAndNewlines)),
                charterVersion: invite.charterVersion)
            UIApplication.shared.endEditing()
            app.startOnboarding(u)
        } catch let e as ServiceError where e.status == 409 {
            model.taken = model.username.lowercased()
            backToAccount()
        } catch let e as ServiceError where e.status == 401 {
            model.error = "رابط الدعوة انتهت صلاحيته أو استُخدم — اطلب رابطًا جديدًا من الإدارة."; shake += 1
        } catch {
            model.error = "ما قدرنا ننشئ حسابك — راجع البيانات وجرّب مرة ثانية."; shake += 1
        }
    }
}
