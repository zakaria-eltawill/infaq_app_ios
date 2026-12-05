import SwiftUI

/// `/me` «دائرتي» (`ed`) — SCREENS.md §18.
struct MeView: View {
    @Environment(AppState.self) private var app
    @State private var mine: [MyContribution]?
    @State private var mineFailed = false
    @State private var showAll = false
    @State private var guaranteed: Int = 0
    @State private var showCharter = false

    var body: some View {
        Page {
            if let u = app.user {
                header(u)
                charterBand(u)
                contributions
                menu(u)
            }
        }
        .sheet(isPresented: $showCharter) { CharterSheet().environment(app) }
        .task(id: app.reloadToken) { await load() }
    }

    private func load() async {
        mineFailed = false
        do { mine = try await app.services.contributions.mine() } catch { mineFailed = true }
        let cases = (try? await app.services.cases.cases()) ?? []
        guaranteed = cases.filter { $0.guarantorUsername == app.user?.username && [.approved, .focus, .delivering, .resolved].contains($0.status) }.count
    }

    private func header(_ u: User) -> some View {
        HStack(alignment: .center, spacing: 16) {
            Text(u.username.prefix(1).uppercased()).font(Typo.display(24, .bold)).foregroundStyle(Palette.onSolid)
                .frame(width: 64, height: 64).background(Circle().fill(Palette.solid))
            VStack(alignment: .leading, spacing: 4) {
                Text(u.username).font(Typo.display(24, .bold)).foregroundStyle(Palette.ink)
                Text("عضو منذ \(Fmt.month(DoneCard.ym(u.createdAt)))").font(Typo.body(14)).foregroundStyle(Palette.faint)
            }
            Spacer(minLength: 0)
        }
        .overlay(alignment: .bottomLeading) { EmptyView() }
        .padding(.bottom, 2)
        .safeAreaInset(edge: .bottom, spacing: 12) {
            HStack(spacing: 8) {
                Chip("عضو")
                if guaranteed > 0 { Chip(guaranteed == 1 ? "ضامن — حالة واحدة" : "ضامن — \(guaranteed) حالات") }
                if u.isCommittee { Chip("عضو لجنة", tone: .solid) }
                Spacer()
            }
        }
    }

    private func charterBand(_ u: User) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("الميثاق").font(Typo.quran(18, bold: true)).foregroundStyle(Palette.emph)
                if let d = u.charterAcceptedAt {
                    Text("قبلته في \(Self.iso(d))").font(Typo.body(12)).foregroundStyle(Palette.faint)
                }
            }
            Spacer()
            Button { showCharter = true } label: {
                Text("اقرأ الميثاق").font(Typo.body(14, .semibold)).foregroundStyle(Palette.emph)
                    .padding(.horizontal, 20).frame(minHeight: 46)
                    .overlay(RoundedRectangle(cornerRadius: Radius.button).strokeBorder(Palette.accent, lineWidth: 1.5))
            }
            .buttonStyle(PressScale())
        }
        .padding(.horizontal, 24).padding(.vertical, 20)
        .background(Palette.ayahBg)
        .overlay(alignment: .top) { Rectangle().fill(Palette.gold).frame(height: 2) }
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.gold).frame(height: 2) }
    }
    static func iso(_ d: Date) -> String { let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"; return f.string(from: d) }

    private var contributions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("مساهماتي").font(Typo.display(19)).foregroundStyle(Palette.emph)
            if let mine {
                if mine.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("لم تزرع حبّتك الأولى بعد").font(Typo.body(16, .semibold)).foregroundStyle(Palette.ink)
                        Text("حين تساهم في حالة التركيز، تظهر مساهمتك هنا.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                        Button("اذهب لحالة التركيز") { app.select(.home) }.buttonStyle(InfaqButtonStyle(variant: .secondary)).padding(.top, 4)
                    }
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array((showAll ? mine : Array(mine.prefix(5))).enumerated()), id: \.element.id) { i, k in
                            ContributionRow(k: k).padding(.vertical, 12)
                                .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Palette.rule).frame(height: 1) } }
                        }
                    }
                    if mine.count > 5 && !showAll {
                        Button { showAll = true } label: { TextLinkLabel(text: "أظهرها كلها (\(mine.count))") }.buttonStyle(.plain)
                    }
                }
            } else if mineFailed {
                HStack {
                    Text("لم تصلنا مساهماتك. هي محفوظة كما هي.").font(Typo.body(15)).foregroundStyle(Palette.muted)
                    Spacer()
                    Button { Task { await load() } } label: { TextLinkLabel(text: "جرّب مرة ثانية") }.buttonStyle(.plain)
                }
            } else {
                Skeleton(height: 96).accessibilityLabel("نحمّل مساهماتك")
            }
            Text(Copy.privacy).font(Typo.body(13)).foregroundStyle(Palette.faint)
        }
        .padding(.horizontal, 22).padding(.vertical, 20).frame(maxWidth: .infinity, alignment: .leading).card()
    }

    private func menu(_ u: User) -> some View {
        VStack(spacing: 0) {
            menuRow(icon: "bell", title: "التنبيهات", sub: app.unread > 0 ? "\(app.unread) غير مقروءة" : nil) { app.push(.notifications) }
            if guaranteed > 0 { divider; menuRow(icon: "tab-guarantees", title: "ضماناتي") { app.push(.guarantor) } }
            if u.isCommittee { divider; menuRow(icon: "tab-committee", title: "اللجنة — المراجعة والتقييم") { app.select(.committee) } }
            if u.isAdmin { divider; menuRow(icon: "user-plus", title: "الإدارة — الدعوات والأعضاء") { app.push(.admin) } }
            divider
            HStack {
                HStack(spacing: 12) {
                    Icon("theme-moon", size: 18).foregroundStyle(Palette.accent)
                    Text("المظهر الداكن").font(Typo.body(14, .semibold)).foregroundStyle(Palette.ink)
                }
                Spacer()
                InfaqSwitch(isOn: Binding(get: { app.theme == .dark || (app.theme == .system && UITraitCollection.current.userInterfaceStyle == .dark) },
                                          set: { app.theme = $0 ? .dark : .light }))
                    .accessibilityLabel("المظهر الداكن")
            }
            .padding(.horizontal, 24).padding(.vertical, 16)
            divider
            Button { Task { await app.logout() } } label: {
                Text("تسجيل الخروج").font(Typo.body(14, .semibold)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 24).padding(.vertical, 16).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .background(RoundedRectangle(cornerRadius: Radius.card).fill(Palette.paper))
        .overlay(RoundedRectangle(cornerRadius: Radius.card).strokeBorder(Palette.rule, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
    }
    private var divider: some View { Rectangle().fill(Palette.rule).frame(height: 1) }
    private func menuRow(icon: String, title: String, sub: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 12) {
                    Icon(icon, size: 18).foregroundStyle(Palette.accent)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(title).font(Typo.body(14, .semibold)).foregroundStyle(Palette.ink)
                        if let sub { Text(sub).font(Typo.body(12)).foregroundStyle(Palette.faint) }
                    }
                }
                Spacer()
                Icon("chevron", size: 16).foregroundStyle(Palette.faint).scaleEffect(x: -1).environment(\.layoutDirection, .leftToRight)
            }
            .padding(.horizontal, 24).padding(.vertical, 16).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ContributionRow: View {
    let k: MyContribution
    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            SingleGrain(size: 14, pale: !k.isConfirmed)
            VStack(alignment: .leading, spacing: 2) {
                Text(k.caseSummary).font(Typo.body(15, .semibold)).foregroundStyle(Palette.ink).lineLimit(2)
                Text([k.method.label, Fmt.relative(k.createdAt), k.referenceCode].compactMap { $0 }.joined(separator: " · "))
                    .font(Typo.body(13)).foregroundStyle(Palette.faint)
                Text(k.isConfirmed ? (k.confirmer == .committee ? "أكّدتها اللجنة" : "أكّدها الضامن") : k.confirmer.countsWhen)
                    .font(Typo.body(13)).foregroundStyle(k.isConfirmed ? Palette.accent : Palette.muted)
            }
            Spacer(minLength: 0)
            if k.method == .inKind || (k.confirmedAmount ?? k.amount) == nil {
                Text(k.items.joined(separator: "، ")).font(Typo.body(14)).foregroundStyle(Palette.muted).lineLimit(2).frame(maxWidth: 160)
            } else {
                Text("\(Fmt.money(k.confirmedAmount ?? k.amount ?? 0)) د.ل").font(Typo.figure(16, .medium)).foregroundStyle(Palette.ink)
            }
        }
    }
}

/// Switch (`Ac`): 52×30 track, 22 knob.
struct InfaqSwitch: View {
    @Binding var isOn: Bool
    var tint: Color = Palette.solid      // clay-ink for «فكّ رقبة»
    var body: some View {
        Button { withAnimation(Motion.bouncy) { isOn.toggle() } } label: {
            // Web RTL switch: off → knob at the start (right); on → knob slides to the left.
            Circle().fill(isOn ? Palette.paper : Palette.edge).frame(width: 22, height: 22)
                .frame(maxWidth: .infinity, alignment: isOn ? .leading : .trailing)
                .padding(4)
            .frame(width: 52, height: 30)
            .background(Capsule().fill(isOn ? tint : .clear))
            .overlay(Capsule().strokeBorder(isOn ? .clear : Palette.edge, lineWidth: 1.5))
            .environment(\.layoutDirection, .leftToRight)
            .frame(width: 52, height: 44)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
        .accessibilityValue(isOn ? "1" : "0")
        .accessibilityAddTraits(.isToggle)
    }
}

/// Charter sheet from «اقرأ الميثاق».
struct CharterSheet: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("الميثاق").font(Typo.quran(20, bold: true)).foregroundStyle(Palette.emph)
                if let u = app.user {
                    Text("النسخة \(u.charterVersion) · \(Fmt.month(u.charterMonth)) · سبعة عهود، لكل عهد آية").font(Typo.body(14)).foregroundStyle(Palette.faint)
                }
                Text("أتعهد بصفتي عضوًا في دائرة إنفاق:").font(Typo.body(17)).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, alignment: .leading)
                PledgeList()
                Button("تمّ") { dismiss() }.buttonStyle(InfaqButtonStyle(variant: .secondary, fullWidth: true))
            }
            .padding(.horizontal, 24).padding(.top, 28).padding(.bottom, 32)
        }
        .background(Palette.raised.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(Radius.sheet)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

struct PledgeList: View {
    static let pledges: [(String, String, Ayah)] = [
        ("أولًا", "أن يكون عطائي لوجه الله، لا لثناءٍ ولا لذكر.", .baqara271),
        ("ثانيًا", "أن أستر ما أعلم من أحوال الناس، فلا أُفشي حالةً ولا اسمًا ولا مبلغًا.", .baqara273),
        ("ثالثًا", "ألّا أُتبع ما أنفقتُ منًّا ولا أذى، وألّا أسأل «من أخذ؟».", .baqara262),
        ("رابعًا", "أن أعطي من الطيّبات التي أرضاها لنفسي وأهلي.", .baqara267),
        ("خامسًا", "إن ضمنتُ حالةً، أن أحمل الأمانة كاملة: أستلم وأوصل وأوثّق في وقتها.", .nisa58),
        ("سادسًا", "أن أقبل قرارات اللجنة وترتيب الطابور بصدرٍ رحب.", .shura38),
        ("سابعًا", "أن أذكّر إخوتي بالخير برفق، بلا استعجالٍ ولا ضغط.", .balad17),
    ]
    var body: some View {
        VStack(alignment: .leading, spacing: 26) {
            ForEach(Self.pledges, id: \.0) { ord, text, ayah in
                VStack(alignment: .leading, spacing: 14) {
                    (Text(ord).font(Typo.display(20)).foregroundStyle(Palette.emph) + Text(" — " + text).font(Typo.body(17)).foregroundStyle(Palette.ink))
                        
                    AyahFrame(ayah: ayah)
                }
            }
        }
    }
}
