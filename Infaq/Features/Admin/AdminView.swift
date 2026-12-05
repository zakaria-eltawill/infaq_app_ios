import SwiftUI

/// `/admin` «الإدارة» (`vd`) — ADMIN only: invites, members, roles and status.
struct AdminView: View {
    @Environment(AppState.self) private var app
    @State private var invites: [AdminInvite]?
    @State private var members: [Member]?
    @State private var link: OneTimeLink?
    @State private var creating = false
    @State private var createError: String?
    @State private var copied = false
    @State private var sheet: AdminSheet?

    private var active: [AdminInvite] { invites?.filter { $0.state == .active } ?? [] }
    private var past: [AdminInvite] { invites?.filter { $0.state != .active } ?? [] }
    private var committeeCount: Int { members?.filter { $0.status == .active && $0.roles.contains(.committee) }.count ?? 0 }

    var body: some View {
        Page(title: "الإدارة", note: "الدعوات وأعضاء الدائرة وأدوارهم.", hideTabs: false) {
            inviteCard.riseIn(0)
            invitesSection.riseIn(1)
            membersSection.riseIn(2)
            VStack(alignment: .leading, spacing: 8) {
                Text("عن الدعوات").font(Typo.display(17)).foregroundStyle(Palette.emph)
                Text("الانضمام بدعوة فقط. كل رابط لشخص واحد، ويصلح 7 أيام من إنشائه.").font(Typo.body(14)).foregroundStyle(Palette.muted)
                Text("يظهر الرابط مرة واحدة عند إنشائه؛ لا يُحفظ إلا بصمته المشفّرة، فلا يمكن عرضه لاحقًا. إن ضاع، أنشئ رابطًا جديدًا.")
                    .font(Typo.body(14)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: Radius.card, style: .continuous).fill(Palette.panel))
        }
        .animation(Motion.spring, value: invites)
        .animation(Motion.spring, value: members)
        .animation(Motion.spring, value: link)
        .task { await load() }
        .refreshable { await load() }
        .sheet(item: $sheet) { s in
            Group {
                switch s {
                case .roles(let m): RolesSheet(member: m, committeeCount: committeeCount) { done() }
                case .reset(let m): ResetLinkSheet(member: m)
                case .status(let m, let st): StatusSheet(member: m, status: st) { done() }
                case .cancelInvite(let id): CancelInviteSheet(inviteId: id) { done() }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
            .presentationBackground(Palette.paper)
            .environment(\.layoutDirection, .rightToLeft)
        }
    }

    private func load() async {
        async let i = try? app.services.admin.invites()
        async let m = try? app.services.admin.members()
        let (iv, mv) = await (i, m)
        invites = iv ?? []; members = mv ?? []
    }
    private func done() { sheet = nil; Task { await load() } }

    // MARK: Invite card

    private var inviteCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ادعُ عضوًا جديدًا").font(Typo.display(19)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader)
            if let current = link {
                let url = "https://infaaq.ly/join/\(current.token)"
                Text(verbatim: "جاهز — صالح حتى \(Fmt.dayMonth(current.expiresAt)). انسخه أو أرسله الآن؛ لن يظهر مرة أخرى.")
                    .font(Typo.body(14)).foregroundStyle(Palette.muted)
                LinkBox(url: url)
                VStack(alignment: .leading, spacing: 10) {
                    WhatsAppLink(title: "أرسل عبر واتساب", phone: nil,
                                 text: "السلام عليكم، هذه دعوتك للانضمام إلى دائرة إنفاق:\n\(url)\nالرابط لمرة واحدة وصالح 7 أيام.")
                    HStack(spacing: 10) {
                        Button(copied ? "نُسخ الرابط" : "انسخ الرابط") { UIPasteboard.general.string = url; copied = true }
                            .buttonStyle(InfaqButtonStyle(variant: .secondary))
                            .accessibilityIdentifier("admin.copy")
                        Button("رابط آخر") { link = nil; copied = false }.buttonStyle(InfaqButtonStyle(variant: .tertiary))
                    }
                }
                .sensoryFeedback(.success, trigger: copied)
            } else {
                Text("رابط لمرة واحدة، صالح 7 أيام. أرسله لمن تثق به مباشرة.").font(Typo.body(14)).foregroundStyle(Palette.muted)
                if let createError { InlineAlert(text: createError) }
                Button("أنشئ رابط دعوة") { Task { await createInvite() } }
                    .buttonStyle(InfaqButtonStyle(variant: .primary, loading: creating))
                    .accessibilityIdentifier("admin.invite")
            }
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }

    private func createInvite() async {
        creating = true; createError = nil; copied = false
        do { link = try await app.services.admin.createInvite(); invites = try? await app.services.admin.invites() }
        catch { createError = "ما قدرنا ننشئ رابط الدعوة — جرّب مرة ثانية." }
        creating = false
    }

    // MARK: Invites

    private var invitesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionTitle(title: "الدعوات")
            if let invites {
                if invites.isEmpty {
                    Text("لا دعوات بعد.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                } else {
                    if !active.isEmpty {
                        Text(verbatim: "بانتظار الاستخدام (\(active.count))").font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink)
                        VStack(spacing: 0) {
                            ForEach(active) { i in
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(verbatim: "سارية حتى \(Fmt.dayMonth(i.expiresAt))").font(Typo.body(15)).foregroundStyle(Palette.ink)
                                        Text(verbatim: "أُنشئت \(Fmt.dayMonth(i.createdAt))").font(Typo.body(13)).foregroundStyle(Palette.faint)
                                    }
                                    Spacer()
                                    RowAction("ألغِ") { sheet = .cancelInvite(i.id) }
                                }
                                .padding(.vertical, 10)
                                if i.id != active.last?.id { Rectangle().fill(Palette.rule).frame(height: 1) }
                            }
                        }
                    }
                    if !past.isEmpty {
                        VStack(spacing: 0) {
                            ForEach(past) { i in
                                HStack {
                                    Text(verbatim: i.state == .used ? "استُخدمت — \(i.usedByName ?? "")" : i.state == .revoked ? "أُلغيت" : "انتهت صلاحيتها")
                                        .font(Typo.body(14)).foregroundStyle(Palette.muted)
                                    Spacer()
                                    Text(verbatim: "أُنشئت \(Fmt.dayMonth(i.createdAt))").font(Typo.body(13)).foregroundStyle(Palette.faint)
                                }
                                .padding(.vertical, 10)
                                if i.id != past.last?.id { Rectangle().fill(Palette.rule).frame(height: 1) }
                            }
                        }
                    }
                }
            } else {
                Skeleton(height: 64, radius: Radius.card)
            }
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }

    // MARK: Members

    private var membersSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            SectionTitle(title: members.map { "الأعضاء (\($0.count))" } ?? "الأعضاء ")
            if let members {
                ForEach(members) { m in
                    MemberRow(member: m, isSelf: m.id == app.user?.id) { sheet = $0 }
                    if m.id != members.last?.id { Rectangle().fill(Palette.rule).frame(height: 1) }
                }
            } else {
                Skeleton(height: 96, radius: Radius.card).padding(.top, 8)
            }
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }
}

enum AdminSheet: Identifiable {
    case roles(Member), reset(Member), status(Member, Member.Status), cancelInvite(String)
    var id: String {
        switch self {
        case .roles(let m): "roles-\(m.id)"
        case .reset(let m): "reset-\(m.id)"
        case .status(let m, let s): "status-\(m.id)-\(s.rawValue)"
        case .cancelInvite(let i): "invite-\(i)"
        }
    }
}

/// `hd` / `gd`
private let roleLabels: [Role: String] = [.admin: "إدارة", .committee: "لجنة", .auditor: "مدقّق", .member: "عضو"]
private let statusLabels: [Member.Status: String] = [.paused: "موقوف مؤقتًا", .left: "غادر الدائرة"]

private struct MemberRow: View {
    let member: Member
    let isSelf: Bool
    let open: (AdminSheet) -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(member.displayName).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                ForEach(member.roles, id: \.self) { r in
                    Text(roleLabels[r] ?? r.rawValue).font(Typo.body(12)).foregroundStyle(Palette.chipInk)
                        .padding(.horizontal, 10).padding(.vertical, 2).background(Capsule().fill(Palette.chip))
                }
                if let s = statusLabels[member.status] {
                    Text(s).font(Typo.body(12)).foregroundStyle(Palette.clayInk)
                        .padding(.horizontal, 10).padding(.vertical, 2).background(Capsule().fill(Palette.ayahBg))
                }
            }
            .lineLimit(1).minimumScaleFactor(0.8)
            HStack(spacing: 10) {
                Text(verbatim: "\u{2066}@\(member.username)\u{2069}").font(Typo.body(14)).foregroundStyle(Palette.muted)
                if let p = member.phone, let url = URL(string: "https://wa.me/\(p.filter(\.isNumber))") {
                    Link(destination: url) { Text(verbatim: "\u{2066}\(p)\u{2069}").font(Typo.body(14)).underline().foregroundStyle(Palette.emph) }
                }
            }
            if let a = member.address { Text(a).font(Typo.body(14)).foregroundStyle(Palette.muted) }
            Text(verbatim: "انضم \(Fmt.dayMonth(member.createdAt)) · " + (member.profileComplete
                ? (member.charterAcceptedAt.map { "قبِل الميثاق \(Fmt.dayMonth($0))" } ?? "لم يقبل الميثاق بعد")
                : "لم يُكمل بياناته بعد"))
                .font(Typo.body(12)).foregroundStyle(Palette.faint)
            ChipFlow(spacing: 4) {
                if member.status == .active {
                    RowAction("الأدوار") { open(.roles(member)) }
                    RowAction("رابط كلمة سرّ جديدة") { open(.reset(member)) }
                    if !isSelf {
                        RowAction("إيقاف مؤقت") { open(.status(member, .paused)) }
                        RowAction("إخراج من الدائرة") { open(.status(member, .left)) }
                    }
                } else {
                    RowAction("إعادة تفعيل") { open(.status(member, .active)) }
                    if member.status == .paused { RowAction("إخراج من الدائرة") { open(.status(member, .left)) } }
                }
            }
            .padding(.leading, -12)
        }
        .padding(.vertical, 14)
        .accessibilityElement(children: .contain)
    }
}

/// `_d`: small row action.
private struct RowAction: View {
    let title: String
    let action: () -> Void
    init(_ title: String, action: @escaping () -> Void) { self.title = title; self.action = action }
    var body: some View {
        Button(title, action: action)
            .font(Typo.body(14, .medium)).foregroundStyle(Palette.emph)
            .padding(.horizontal, 12).frame(minHeight: 44)
            .accessibilityIdentifier("admin.\(title)")
    }
}

private struct LinkBox: View {
    let url: String
    var body: some View {
        Text(verbatim: url).font(Typo.figure(14)).foregroundStyle(Palette.ink).textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14).padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: Radius.row, style: .continuous).fill(Palette.paper2))
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityIdentifier("admin.link")
    }
}

private struct WhatsAppLink: View {
    let title: String
    let phone: String?
    let text: String
    var body: some View {
        let q = text.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed.subtracting(CharacterSet(charactersIn: "&=?+"))) ?? ""
        if let url = URL(string: "https://wa.me/\(phone?.filter(\.isNumber) ?? "")?text=\(q)") {
            Link(destination: url) {
                HStack(spacing: 8) { Icon("phone", size: 18); Text(title).font(Typo.body(15, .semibold)) }
                    .foregroundStyle(Palette.onSolid).padding(.horizontal, 20).frame(minHeight: 44)
                    .background(RoundedRectangle(cornerRadius: Radius.button, style: .continuous).fill(Palette.solid))
            }
        }
    }
}

// MARK: - Sheets (`od`)

private struct SheetFrame<Content: View>: View {
    let title: String
    let confirm: String
    let busy: Bool
    let error: String?
    var confirmDisabled = false
    let onConfirm: () -> Void
    let onBack: () -> Void
    @ViewBuilder var content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(title).font(Typo.display(20, .bold)).foregroundStyle(Palette.emph).accessibilityAddTraits(.isHeader)
                VStack(alignment: .leading, spacing: 10) { content() }
                    .font(Typo.body(16)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                if let error { InlineAlert(text: error) }
                HStack(spacing: 12) {
                    Button("رجوع", action: onBack).buttonStyle(InfaqButtonStyle(variant: .tertiary))
                    Button(confirm, action: onConfirm).buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true, loading: busy))
                        .disabled(confirmDisabled)
                        .accessibilityIdentifier("admin.confirm")
                }
                .padding(.top, 4)
            }
            .padding(24)
        }
        .animation(Motion.spring, value: error)
    }
}

/// `Es`
private func adminError(_ e: Error) -> String {
    let codes = [
        "COMMITTEE_FULL": "اللجنة مكتملة (5 أعضاء). أزل أحدهم أولًا.",
        "COMMITTEE_MINIMUM": "لا تقلّ اللجنة عن 3 أعضاء. أضف البديل أولًا، ثم أزل هذا العضو.",
        "LAST_ADMIN": "لا بد أن تبقى في الدائرة إدارة واحدة على الأقل.",
        "AUDITOR_EXCLUSIVE": "المدقّق لا يكون في اللجنة ولا في الإدارة.",
        "USER_NOT_ACTIVE": "هذا العضو غير نشط. أعد تفعيله أولًا.",
        "CANNOT_DEACTIVATE_SELF": "لا يمكنك إيقاف حسابك أو إخراجه بنفسك.",
        "INVITE_USED": "استُخدمت هذه الدعوة بالفعل.",
        "INVITE_REVOKED": "أُلغيت هذه الدعوة من قبل.",
    ]
    return (e as? ServiceError)?.code.flatMap { codes[$0] } ?? "ما قدرنا نحفظ التغيير — جرّب مرة ثانية."
}

/// `ud`: roles, then a confirmation of what changes.
private struct RolesSheet: View {
    let member: Member
    let committeeCount: Int
    let onDone: () -> Void
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var roles: Set<Role>
    @State private var confirming = false
    @State private var busy = false
    @State private var error: String?
    static let options: [(Role, String, String)] = [
        (.committee, "اللجنة", "تراجع الحالات وتقرّر فيها."),
        (.auditor, "المدقّق", "لا يكون في اللجنة ولا في الإدارة."),
        (.admin, "الإدارة", "الدعوات والأعضاء."),
    ]

    init(member: Member, committeeCount: Int, onDone: @escaping () -> Void) {
        self.member = member; self.committeeCount = committeeCount; self.onDone = onDone
        _roles = State(initialValue: Set(member.roles.filter { $0 != .member }))
    }
    private var added: [(Role, String, String)] { Self.options.filter { !member.roles.contains($0.0) && roles.contains($0.0) } }
    private var removed: [(Role, String, String)] { Self.options.filter { member.roles.contains($0.0) && !roles.contains($0.0) } }
    private func locked(_ r: Role) -> Bool {
        !roles.contains(r) && (r == .auditor ? (roles.contains(.committee) || roles.contains(.admin)) : roles.contains(.auditor))
    }

    var body: some View {
        if confirming {
            SheetFrame(title: "أدوار \(member.displayName)", confirm: "أكّد التغيير", busy: busy, error: error,
                       onConfirm: { Task { await save() } }, onBack: { withAnimation(Motion.spring) { confirming = false } }) {
                ForEach(added, id: \.0) { Text(verbatim: "يُضاف إلى \($0.1).") }
                ForEach(removed, id: \.0) { Text(verbatim: "يُزال من \($0.1).") }
                Text("يسري التغيير فورًا." + (removed.contains { $0.0 == .committee } ? " تبقى تقييماته وموافقاته السابقة في السجلّ كما هي." : ""))
            }
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: "أدوار \(member.displayName)").font(Typo.display(20, .bold)).foregroundStyle(Palette.emph)
                        Text(verbatim: "كل حساب عضو في الدائرة. في اللجنة الآن \(committeeCount) من 5، ولا تقلّ عن 3.")
                            .font(Typo.body(14)).foregroundStyle(Palette.faint)
                    }
                    VStack(spacing: 0) {
                        ForEach(Self.options, id: \.0) { o in
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(o.1).font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                                    Text(o.2).font(Typo.body(13)).foregroundStyle(Palette.faint)
                                }
                                Spacer()
                                InfaqSwitch(isOn: Binding(get: { roles.contains(o.0) }, set: { on in
                                    error = nil
                                    if on { roles.insert(o.0) } else { roles.remove(o.0) }
                                }))
                                .disabled(locked(o.0)).opacity(locked(o.0) ? 0.45 : 1)
                                .accessibilityLabel(o.1)
                            }
                            .frame(minHeight: 64)
                            if o.0 != .admin { Rectangle().fill(Palette.rule).frame(height: 1) }
                        }
                    }
                    if let error { InlineAlert(text: error) }
                    HStack(spacing: 12) {
                        Button("إلغاء") { dismiss() }.buttonStyle(InfaqButtonStyle(variant: .tertiary))
                        Button("راجع التغيير") { error = nil; withAnimation(Motion.spring) { confirming = true } }
                            .buttonStyle(InfaqButtonStyle(variant: .primary, fullWidth: true))
                            .disabled(added.isEmpty && removed.isEmpty)
                            .accessibilityIdentifier("admin.review")
                    }
                }
                .padding(24)
            }
        }
    }

    private func save() async {
        busy = true; error = nil
        do {
            try await app.services.admin.setRoles(userId: member.id, roles: [.member] + Self.options.map(\.0).filter { roles.contains($0) })
            busy = false; onDone()
        } catch {
            busy = false; self.error = adminError(error); withAnimation(Motion.spring) { confirming = false }
        }
    }
}

/// `dd`: one-time password-reset link.
private struct ResetLinkSheet: View {
    let member: Member
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var link: OneTimeLink?
    @State private var busy = false
    @State private var error: String?
    @State private var copied = false

    var body: some View {
        if let current = link {
            let url = "https://infaaq.ly/reset/\(current.token)"
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("الرابط جاهز").font(Typo.display(20, .bold)).foregroundStyle(Palette.emph)
                    Text(verbatim: "صالح حتى \(Fmt.dayMonth(current.expiresAt)). أرسله الآن؛ لن يظهر مرة أخرى.").font(Typo.body(16)).foregroundStyle(Palette.muted)
                    LinkBox(url: url)
                    WhatsAppLink(title: member.phone != nil ? "أرسل له عبر واتساب" : "أرسل عبر واتساب", phone: member.phone,
                                 text: "السلام عليكم \(member.displayName)، هذا رابط لتعيين كلمة سرّ جديدة لحسابك في إنفاق:\n\(url)\nاسم المستخدم: \(member.username)\nالرابط لمرة واحدة وصالح 24 ساعة.")
                    HStack(spacing: 10) {
                        Button(copied ? "نُسخ الرابط" : "انسخ الرابط") { UIPasteboard.general.string = url; copied = true }
                            .buttonStyle(InfaqButtonStyle(variant: .secondary))
                        Button("تمّ") { dismiss() }.buttonStyle(InfaqButtonStyle(variant: .tertiary))
                    }
                }
                .padding(24)
            }
            .sensoryFeedback(.success, trigger: copied)
        } else {
            SheetFrame(title: "رابط كلمة سرّ جديدة لـ\(member.displayName)", confirm: "أنشئ الرابط", busy: busy, error: error,
                       onConfirm: { Task { await create() } }, onBack: { dismiss() }) {
                Text("رابط لمرة واحدة، صالح 24 ساعة. يضع به العضو كلمة سرّ جديدة.")
                Text("عند استخدامه تُغلق كل جلساته على كل الأجهزة. أي رابط سابق له لم يُستخدم يتوقف الآن.")
            }
        }
    }
    private func create() async {
        busy = true; error = nil
        do { let l = try await app.services.admin.passwordReset(userId: member.id); withAnimation(Motion.spring) { link = l } }
        catch { self.error = adminError(error) }
        busy = false
    }
}

/// `pd`: pause, remove, or reactivate.
private struct StatusSheet: View {
    let member: Member
    let status: Member.Status
    let onDone: () -> Void
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var busy = false
    @State private var error: String?

    private var copy: (title: String, body: [String], confirm: String) {
        let n = member.displayName
        switch status {
        case .paused: return ("إيقاف \(n) مؤقتًا", ["يخرج من كل أجهزته فورًا، ولا يستطيع الدخول حتى تعيد تفعيله.", "لا يُحذف شيء من سجلّه."], "أوقفه مؤقتًا")
        case .left: return ("إخراج \(n) من الدائرة", ["يخرج من كل أجهزته فورًا، ولا يستطيع الدخول.", "يبقى سجلّه ومساهماته كما هي، ويمكنك إعادة تفعيله لاحقًا."], "أخرجه من الدائرة")
        case .active: return ("إعادة تفعيل \(n)", ["يستطيع الدخول من جديد بكلمة سرّه، بأدواره السابقة نفسها."], "أعد تفعيله")
        }
    }
    private var roleNames: [String] {
        let l: [Role: String] = [.committee: "اللجنة", .auditor: "المدقّق", .admin: "الإدارة"]
        return member.roles.compactMap { l[$0] }
    }

    var body: some View {
        SheetFrame(title: copy.title, confirm: copy.confirm, busy: busy, error: error, onConfirm: { Task { await save() } }, onBack: { dismiss() }) {
            ForEach(copy.body, id: \.self) { Text($0) }
            if status != .active && !roleNames.isEmpty {
                Text(verbatim: "أدواره (\(roleNames.joined(separator: "، "))) تبقى مسجّلة لكنه لا يمارسها وهو غير نشط.")
            }
        }
    }
    private func save() async {
        busy = true; error = nil
        do { try await app.services.admin.setStatus(userId: member.id, status: status); busy = false; onDone() }
        catch { busy = false; self.error = adminError(error) }
    }
}

/// `md`
private struct CancelInviteSheet: View {
    let inviteId: String
    let onDone: () -> Void
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var busy = false
    @State private var error: String?
    var body: some View {
        SheetFrame(title: "إلغاء الدعوة", confirm: "ألغِ الدعوة", busy: busy, error: error, onConfirm: { Task { await save() } }, onBack: { dismiss() }) {
            Text("يتوقف الرابط فورًا. إن كنت أرسلته لأحد، أخبره أنه لم يعد صالحًا.")
        }
    }
    private func save() async {
        busy = true; error = nil
        do { try await app.services.admin.revokeInvite(id: inviteId); busy = false; onDone() }
        catch { busy = false; self.error = adminError(error) }
    }
}
